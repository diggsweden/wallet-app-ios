// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import DesignSystem
import ErrorReporting
import SDWebImageSwiftUI
import SwiftAccessMechanism
import SwiftUI
import UIComponents
import WalletGatewayInterface

struct WalletSetupView: View {
  @State private var viewModel: WalletSetupViewModel

  init(
    pin: String,
    gatewayApi: GatewayApi & HSMTransport,
    actions: WalletSetupActions,
  ) {
    _viewModel = State(
      wrappedValue: WalletSetupViewModel(
        service: BFFWalletSetupService(
          gatewayApi: gatewayApi,
          onAccountCreated: actions.onAccountCreated,
          onServerParameters: actions.onServerParameters,
          onBackendGeneration: actions.onBackendGeneration,
        ),
        pin: pin,
        onComplete: actions.onComplete,
      )
    )
  }

  var body: some View {
    WalletSetupContent(state: viewModel.state) {
      Task { await viewModel.retry() }
    }
    .task { await viewModel.setup() }
  }
}

struct WalletSetupContent: View {
  let state: WalletSetupState
  var onRetry: @Sendable () -> Void = {}

  var body: some View {
    VStack(spacing: 16) {
      content
    }
    .animation(.default, value: state)
  }

  @ViewBuilder
  private var content: some View {
    switch state {
      case .idle:
        EmptyView()

      case let .working(step):
        loadingIndicator(label: step.label)
          .staticAnimation(setTo: nil)

      case let .failed(_, caught):
        errorView(caught: caught)
          .transition(.blurReplace)

      case .complete:
        completeView
          .transition(.blurReplace)
    }
  }

  private func errorView(caught: CaughtError) -> some View {
    ErrorView(
      model: .init(
        primaryButton: .init(
          label: "Försök igen",
          accessibilityHint: "Använd knappen för att försöka igen",
          action: onRetry,
        ),
        errorInfo: caught.errorInfo,
      )
    )
  }

  private var completeView: some View {
    stepLayout {
      Color.clear
    } label: {
      Text(" ")
        .textStyle(.bodyLarge)
        .hidden()
    }
    .overlay {
      VStack(spacing: 24) {
        Image(systemName: "checkmark.circle.fill")
          .font(.system(size: 80))
          .foregroundStyle(.green)
          .accessibilityHidden(true)
        Text("Klart!")
          .textStyle(.h2)
      }
    }
  }

  private func loadingIndicator(label: String) -> some View {
    stepLayout {
      AnimatedImage(
        name: "wallet-loading-transparent.webp",
        bundle: .module,
        isAnimating: .constant(true),
      )
      .resizable()
      .indicator(.activity)
      .scaledToFit()
    } label: {
      HStack(spacing: .zero) {
        Text(label)
          .textStyle(.bodyLarge)
        DotsLoadingView()
      }
    }
  }

  private func stepLayout(
    @ViewBuilder illustration: () -> some View,
    @ViewBuilder label: () -> some View,
  ) -> some View {
    VStack {
      illustration()
        .frame(width: 230, height: 230)
      label()
    }
  }
}
