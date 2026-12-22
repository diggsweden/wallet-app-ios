// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation
import WalletNetworking

public enum PidOfferError: LocalizedError {
  case missingCredentialOffer

  public var errorDescription: String? {
    switch self {
      case .missingCredentialOffer:
        "Kunde inte hämta ID-handling"
    }
  }
}

public struct PidOfferFetcher: Sendable {
  private let issuerUrl: URL
  private let networkClient: any NetworkClient

  public init(issuerUrl: URL, networkClient: any NetworkClient = URLSessionNetworkClient()) {
    self.issuerUrl = issuerUrl
    self.networkClient = networkClient
  }

  public func fetchOffer(authenticate: WebAuthenticator) async throws -> String? {
    if let offer = await generateCredentialOffer() {
      return offer
    }

    return try await generateOfferInBrowser(authenticate)
  }
}

private extension PidOfferFetcher {
  func generateOfferInBrowser(_ authenticate: WebAuthenticator) async throws -> String? {
    guard
      let credentialOfferUri = try await authenticate(
        WebAuthRequest(url: issuerUrl, callbackScheme: "openid-credential-offer")
      )
    else {
      return nil
    }

    guard credentialOfferUri.queryItemValue(for: "credential_offer") != nil
    else {
      throw PidOfferError.missingCredentialOffer
    }

    return credentialOfferUri.absoluteString
  }

  func generateCredentialOffer() async -> String? {
    let url = issuerUrl.appending(path: "issuer/credentialsOffer/create")
    let body = #"{"credentialIds":["eu.europa.ec.eudi.pid_vc_sd_jwt"]}"#

    guard
      let response: CredentialsOfferResponse = try? await networkClient.fetch(
        url,
        method: .post,
        body: Data(body.utf8),
      )
    else {
      return nil
    }

    return response.credentialsOffer
  }
}

private struct CredentialsOfferResponse: Decodable {
  let credentialsOffer: String?
}
