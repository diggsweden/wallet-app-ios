// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import AuthenticationServices
import Issuance
import Onboarding
import SwiftAccessMechanism
import SwiftUI
import Trust
import UIComponents
import WalletGatewayInterface

struct OnboardingFlowView: View {
  let gatewayApiClient: any GatewayApi & HSMTransport
  let trustStore: any TrustStoreInterface
  let userViewModel: UserViewModel
  let onOpenSettings: () -> Void

  @Environment(\.webAuthenticationSession) private var webAuthSession
  @State private var issuanceViewModel: IssuanceViewModel?

  var body: some View {
    OnboardingRootView(
      gatewayApiClient: gatewayApiClient,
      actions: OnboardingActions(
        signIn: userViewModel.signIn,
        resetSession: userViewModel.signOut,
        saveHsmServerParameters: userViewModel.saveHsmServerParameters,
        saveBackendGeneration: userViewModel.saveBackendGeneration,
      ),
      onOpenSettings: onOpenSettings,
      issuanceBar: issuanceBar,
      issuanceActions: .init(
        fetchPidOffer: fetchPidOffer,
        onStartIssuance: startIssuance,
      ),
    ) {
      if let issuanceViewModel {
        IssuanceView(viewModel: issuanceViewModel, usesPinPrompt: false)
      }
    }
  }
}

private extension OnboardingFlowView {
  var issuanceBar: PrimaryBarModel? {
    guard let issuanceViewModel else {
      return nil
    }

    return PrimaryBarModel.issuance(
      step: issuanceViewModel.state.activeStep,
      onLogin: { await issuanceViewModel.login(authenticate: webAuthSession.authenticator) },
      onComplete: { await issuanceViewModel.completeIssuance() },
    )
  }

  func fetchPidOffer() async throws -> String? {
    try await PidOfferFetcher(issuerUrl: AppConfig.pidIssuerUrl)
      .fetchOffer(authenticate: webAuthSession.authenticator)
  }

  func startIssuance(credentialOfferUri: String, onCancel: @escaping () async -> Void) {
    issuanceViewModel = IssuanceViewModel(
      credentialOfferUri: credentialOfferUri,
      gatewayApiClient: gatewayApiClient,
      hsmServerParameters: userViewModel.user.hsmServerParameters,
      trustStore: trustStore,
      actions: .init(
        onSaveCredential: userViewModel.saveCredential,
        onComplete: userViewModel.completeOnboarding,
        onDismiss: onCancel,
      ),
    )
  }
}
