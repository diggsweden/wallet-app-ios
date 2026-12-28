// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation
import SwiftAccessMechanism
import Testing
import Trust
import UIComponents
import WalletGatewayInterface

@testable import User
@testable import WalletDemo

@MainActor
@Suite("Onboarding snapshots", .snapshots(record: .missing))
struct OnboardingSnapshotTests {
  @Test("Onboarding step", arguments: [OnboardingStep.intro, .pin, .verifyPin, .pid])
  func onboardingStep(_ step: OnboardingStep) {
    assertThemedDeviceSnapshots(
      of: onboardingRootView(step: step).withToast,
      testName: String(describing: step),
    )
  }

  @Test("PID")
  func pidSetup() {
    assertThemedSnapshots(
      of: PidSetupView { _ in }.withToast,
      width: 360,
    )
  }

  @Test func walletSetupWorking() {
    assertThemedDeviceSnapshots(of: WalletSetupContent(state: .working(.createAccount)))
  }

  @Test func walletSetupFailed() {
    assertThemedDeviceSnapshots(
      of: WalletSetupContent(
        state: .failed(
          at: .createAccount,
          .init(CancellationError(), at: Date(timeIntervalSince1970: 1_700_000_000)),
        )
      )
    )
  }

  @Test func walletSetupComplete() {
    assertThemedDeviceSnapshots(of: WalletSetupContent(state: .complete))
  }
}

private extension OnboardingSnapshotTests {
  func onboardingRootView(step: OnboardingStep) -> OnboardingRootView {
    OnboardingRootView(
      gatewayApiClient: SnapshotGateway(),
      userSnapshot: UserSnapshot(
        accountId: nil,
        credentials: [],
        hsmServerParameters: nil,
        isOnboardingCompleted: false,
        isReset: false,
        backendGeneration: nil,
      ),
      trustStore: SnapshotTrustStore(),
      initialStep: step,
      actions: OnboardingActions(
        signIn: { _ in },
        saveCredential: { _ in },
        resetSession: {},
        saveHsmServerParameters: { _ in },
        saveBackendGeneration: { _ in },
        onComplete: {},
      ),
      onOpenSettings: {},
    )
  }
}

private struct SnapshotTrustStore: TrustStoreInterface {
  func getTrustAnchors(for serviceType: String) -> [SecCertificate] { [] }
  func getAllTrustAnchors() -> [SecCertificate] { [] }
}

private struct SnapshotGateway: GatewayApi, HSMTransport {
  func getDatabaseGeneration() throws -> Int { 0 }

  func createAccount(publicKey: PublicKeyComponents) throws -> String { "" }
  func getKeyAttestation(keys: [PublicKeyComponents], nonce: String?) throws -> String { "" }
  func getWalletInstanceAttestation(key: PublicKeyComponents) throws -> String { "" }
  func fetchTrustedListProviders() throws -> [URL] { [] }

  func registerState(
    publicKey: JwkKey,
    overwrite: Bool,
    ttl: String?,
  ) throws -> RegisterStateResponse {
    RegisterStateResponse(devAuthorizationCode: nil)
  }

  func perform(_ request: HSMRequest, operation: HSMOperation) throws -> Data { Data() }
}
