// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import CredentialInterfaces
import Foundation
import OpenId4VCInterface
import Presentation
import SwiftAccessMechanism
import Trust
import User

@MainActor
@Observable
final class PresentationViewModel {
  let url: URL
  let credentials: [SavedCredential]
  private let flow = PresentationSession()
  private let hsmTransport: any HSMTransport
  private let hsmServerParameters: HsmServerParameters?
  private let trustStore: any TrustStoreInterface
  private var resolved: ResolvedPresentation?
  private(set) var phase: PresentationPhase = .loading
  private(set) var requiredItems: [PresentationItem] = []
  private(set) var verifierUiModel: VerifierUiModel?
  var optionalItems: [PresentationItem] = []
  var sendError = false

  var selectedItems: [PresentationItem] {
    requiredItems + optionalItems.filter(\.isSelected)
  }

  var sharedCredentials: [CredentialUiModel] {
    var mergedCredentials: [CredentialUiModel] = []
    for credential in selectedItems.map(\.credentialUiModel) {
      let index = mergedCredentials.firstIndex { merged in
        merged.type == credential.type
      }

      if let index {
        let existing = mergedCredentials[index]
        mergedCredentials[index] = CredentialUiModel(
          type: existing.type,
          name: existing.name,
          issuerLogoUrl: existing.issuerLogoUrl,
          claims: existing.claims + credential.claims,
        )
      } else {
        mergedCredentials.append(credential)
      }
    }
    return mergedCredentials
  }

  var sharedClaimCount: Int {
    sharedCredentials.flatMap(\.claims).count
  }

  var isEncrypted: Bool {
    resolved?.encryption != nil
  }

  init(
    url: URL,
    credentials: [SavedCredential],
    hsmTransport: any HSMTransport,
    hsmServerParameters: HsmServerParameters?,
    trustStore: any TrustStoreInterface,
  ) {
    self.url = url
    self.credentials = credentials
    self.hsmTransport = hsmTransport
    self.hsmServerParameters = hsmServerParameters
    self.trustStore = trustStore
  }

  func resolveAndMatchClaims() async {
    do {
      let resolved = try await flow.resolve(
        url: url,
        credentials: credentials,
        trustAnchors: await trustStore.getAllTrustAnchors(),
      )
      self.resolved = resolved

      let items = resolved.candidates.map { candidate in
        PresentationItem(candidate: candidate, isSelected: candidate.required)
      }
      requiredItems = items.filter(\.required)
      optionalItems = items.filter { !$0.required }
      verifierUiModel = resolved.verifierUiModel
      phase = .review
    } catch {
      SentryMonitoring.report(error, flow: .presentation, step: "resolve")
      phase = .error(CaughtError(error))
    }
  }

  func retry() {
    guard case .error = phase else {
      return
    }

    phase = .loading
  }

  func share() {
    guard phase == .review else {
      return
    }

    phase = .pin
  }

  func goBack() {
    guard phase == .pin else {
      return
    }

    phase = .review
  }

  func sendPresentation(_ pin: String) async -> URL? {
    guard phase == .pin, let resolved else {
      sendError = true
      return nil
    }

    phase = .sending

    do {
      let signer = HsmProofSigner(
        transport: hsmTransport,
        parameters: hsmServerParameters,
        pin: pin,
      )
      let submission = try await flow.submit(
        resolved,
        selectedIds: selectedItems.map(\.id),
        signer: signer,
      )
      if submission.redirectUrl == nil {
        phase = .success
      }
      return submission.redirectUrl
    } catch {
      SentryMonitoring.report(error, flow: .presentation, step: "submit")
      phase = .pin
      sendError = true
      return nil
    }
  }
}
