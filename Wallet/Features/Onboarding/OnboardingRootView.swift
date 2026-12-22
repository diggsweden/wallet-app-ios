// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import CredentialInterfaces
import DesignSystem
import SwiftAccessMechanism
import SwiftData
import SwiftUI
import Trust
import UIComponents
import User
import WalletGatewayInterface
import WalletMacros

struct OnboardingRootView: View {
  private let gatewayApiClient: any GatewayApi & HSMTransport
  private let userSnapshot: UserSnapshot
  private let trustStore: any TrustStoreInterface
  private let onOpenSettings: () -> Void

  @Environment(\.theme) private var theme
  @Environment(\.orientation) private var orientation
  @Environment(\.openURL) private var openURL
  @State private var viewModel: OnboardingViewModel
  @State private var issuanceViewModel: IssuanceViewModel?
  @State private var isResetErrorAlertPresented = false

  init(
    gatewayApiClient: any GatewayApi & HSMTransport,
    userSnapshot: UserSnapshot,
    trustStore: any TrustStoreInterface,
    initialStep: OnboardingStep = .intro,
    actions: OnboardingActions,
    onOpenSettings: @escaping () -> Void,
  ) {
    self.gatewayApiClient = gatewayApiClient
    self.userSnapshot = userSnapshot
    self.trustStore = trustStore
    self.onOpenSettings = onOpenSettings
    _viewModel = State(
      wrappedValue: .init(
        step: initialStep,
        actions: actions,
      )
    )
  }

  var body: some View {
    SoftEdgeScrollView(fillsHeight: true) {
      adaptiveStack {
        if viewModel.step != .intro {
          header
        }

        currentStepView
          .id(viewModel.step)
          .transition(
            stepTransition.combined(with: .opacity)
          )
      }
      .animation(.easeInOut, value: viewModel.step)
      .padding(.horizontal, theme.horizontalPadding)
    }
    .toolbar {
      toolbarContent
    }
    .issuanceActionBar(
      step: viewModel.step == .issueCredential ? issuanceViewModel?.state.activeStep : nil,
      onLogin: { await issuanceViewModel?.login(authenticate: $0) },
      onComplete: { await issuanceViewModel?.completeIssuance() },
    )
    .backGesture(isEnabled: viewModel.canGoBack()) {
      viewModel.back()
    }
    .alert("Kunde inte avbryta registreringen", isPresented: $isResetErrorAlertPresented) {
      Button("Försök igen") { resetOnboarding() }
      Button("Stäng", role: .cancel) {}
    }
  }

  private var stepTransition: AnyTransition {
    switch viewModel.stepTransition {
      case .start:
        .scale

      case .forward:
        .push(from: orientation.isLandscape ? .bottom : .trailing)

      case .back:
        .push(from: orientation.isLandscape ? .top : .leading)
    }
  }

  private var header: some View {
    VStack(alignment: .leading, spacing: 40) {
      stepCountView

      title
        .fixedSize(horizontal: false, vertical: true)
        .id(viewModel.step)
        .transition(.blurReplace)
    }
  }

  @ViewBuilder
  private func adaptiveStack<Content: View>(
    @ViewBuilder content: () -> Content
  ) -> some View {
    if viewModel.step == .pin || viewModel.step == .verifyPin, orientation.isLandscape {
      HStack(spacing: 24) {
        content()
      }
    } else {
      VStack(spacing: 12) {
        content()
      }
    }
  }

  @ViewBuilder
  private var stepCountView: some View {
    if let currentStepNumber = viewModel.currentStepNumber {
      VStack(alignment: .leading, spacing: 20) {
        Text("Steg \(currentStepNumber) av \(viewModel.totalSteps)")
        PrimaryProgressView(
          value: CGFloat(currentStepNumber),
          total: CGFloat(viewModel.totalSteps),
        )
      }
    }
  }

  private var title: some View {
    let titleText =
      switch viewModel.step {
        case .intro: ""
        case .pin: "Skapa PIN-kod"
        case .verifyPin: "Bekräfta PIN-kod"
        case .walletSetup: "Sätter upp plånbok"
        case .pid: "Begär personuppgifter"
        case .issueCredential: "Begär personuppgifter"
      }

    return Text(titleText)
      .textStyle(.h1)
  }

  @ViewBuilder
  private var currentStepView: some View {
    switch viewModel.step {
      case .intro:
        WelcomeScreen {
          viewModel.next(from: .intro)
        }

      case .pin:
        PinSetupView("Skapa en sexsiffrig PIN-kod som du" + " använder för att identifiera dig.") {
          pin in
          try viewModel.setPin(pin)
          viewModel.next(from: .pin)
        }

      case .verifyPin:
        PinSetupView("Skriv samma PIN-kod igen för att bekräfta den.") { pin in
          try viewModel.confirmPin(pin)
          viewModel.next(from: .verifyPin)
        }

      case .walletSetup:
        WalletSetupView(
          pin: viewModel.context.pin,
          gatewayApi: gatewayApiClient,
          actions: .init(
            onAccountCreated: { accountId in
              try await viewModel.signIn(accountId: accountId)
            },
            onServerParameters: { parameters in
              try await viewModel.saveHsmServerParameters(parameters)
            },
            onBackendGeneration: { generation in
              try await viewModel.saveBackendGeneration(generation)
            },
            onComplete: {
              viewModel.next(from: .walletSetup)
            },
          ),
        )
        .padding(.top, 30)

      case .pid:
        PidSetupView { credentialOfferUri in
          startIssuance(with: credentialOfferUri)
          viewModel.next(from: .pid)
        }
        .padding(.top, 30)

      case .issueCredential:
        if let issuanceViewModel {
          IssuanceView(viewModel: issuanceViewModel, usesPinPrompt: false)
        } else {
          PidSetupView { credentialOfferUri in
            startIssuance(with: credentialOfferUri)
          }
        }
    }
  }

  @ContentBuilder
  private var toolbarContent: some ToolbarContent {
    if viewModel.canGoBack() {
      ToolbarItem(placement: .navigation) {
        Button {
          viewModel.back()
        } label: {
          Image(systemName: "chevron.left")
            .accessibilityLabel("Tillbaka")
        }
      }
    }

    if viewModel.step == .intro {
      ToolbarItem(placement: .topBarTrailing) {
        Button {
          onOpenSettings()
        } label: {
          Image(systemName: "gearshape")
            .accessibilityLabel("Inställningar")
        }
      }
    } else if viewModel.step != .issueCredential {
      ToolbarItem(placement: .destructiveAction) {
        Button {
          resetOnboarding()
        } label: {
          Image(systemName: "xmark")
            .accessibilityLabel("Stäng")
        }
      }
    }
  }

  private func startIssuance(with credentialOfferUri: String) {
    issuanceViewModel = IssuanceViewModel(
      credentialOfferUri: credentialOfferUri,
      gatewayApiClient: gatewayApiClient,
      hsmServerParameters: userSnapshot.hsmServerParameters,
      trustStore: trustStore,
      actions: .init(
        onSaveCredential: viewModel.saveCredential,
        onComplete: viewModel.onCompleteOnboarding,
        onDismiss: { await viewModel.reset() },
      ),
    )
  }

  private func resetOnboarding() {
    Task { await viewModel.reset() }
  }
}

// TODO: Create mockable flow for OnboardingRootview
// #Preview {
//   OnboardingRootView(
//     gatewayApiClient: GatewayApiMock(),
//     userSnapshot: UserSnapshot(
//       accountId: nil,
//       credentials: [],
//       pid: nil
//     ),
//     savePidCredential: { _ in },
//     signIn: { _ in },
//     onReset: {}
//   )
//   .themed
// }
