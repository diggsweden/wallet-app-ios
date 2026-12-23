// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import AuthenticationServices
import CredentialInterfaces
import DesignSystem
import ErrorReporting
import OpenId4VCInterface
import SwiftUI
import UIComponents

public struct IssuanceView: View {
  let viewModel: IssuanceViewModel
  let usesPinPrompt: Bool

  public init(viewModel: IssuanceViewModel, usesPinPrompt: Bool) {
    self.viewModel = viewModel
    self.usesPinPrompt = usesPinPrompt
  }

  public var body: some View {
    VStack {
      switch viewModel.state {
        case .idle:
          EmptyView()

        case .step(let step):
          issuanceStepView(step)

        case .failed(_, let error):
          ErrorView(
            model: .init(
              primaryButton: .init(
                label: "Försök igen",
                accessibilityHint: "Välj för att försöka igen.",
                asyncAction: {
                  await viewModel.retry()
                },
              ),
              errorInfo: error.errorInfo,
            )
          )
      }
    }
    .task { await viewModel.start() }
    .toolbar { issuanceToolbar }
  }
}

private extension IssuanceView {
  enum Constants {
    static let stepSpacing: CGFloat = 12
  }

  @ContentBuilder
  var issuanceToolbar: some ToolbarContent {
    if shouldShowDismissButton {
      ToolbarItem(placement: .destructiveAction) {
        Button {
          Task {
            await viewModel.dismiss()
          }
        } label: {
          Image(systemName: "xmark")
            .accessibilityLabel("Avbryt")
        }
      }
    }
  }

  var shouldShowDismissButton: Bool {
    guard case .step(let step) = viewModel.state else {
      return true
    }

    switch step {
      case .awaitingCompletion, .complete:
        return false

      default:
        return true
    }
  }

  @ContentBuilder
  func issuanceStepView(_ step: IssuanceStep) -> some View {
    VStack(spacing: Constants.stepSpacing) {
      if let issuerDisplayData = viewModel.issuerDisplayData, step != .awaitingPin {
        IssuerDisplayView(issuerDisplayData: issuerDisplayData)
      }

      switch step {
        case .preparingToAuthorize:
          EmptyView()

        case .awaitingPin:
          pinView

        case let .savingCredential(credential, _, _),
          let .awaitingCompletion(credential),
          let .complete(credential):
          CredentialView(claims: credential.claims)

        default:
          ProgressView()
      }
    }
  }

  @ContentBuilder
  var pinView: some View {
    if usesPinPrompt {
      PinPromptView(
        title: "Godkänn och identifiera",
        subtitle: "Fyll i din pinkod för att begära dina personuppgifter.",
        submitLabel: "Begär personuppgifter",
        onSubmit: enterPin,
      )
    } else {
      ConfirmPinView(onComplete: enterPin)
    }
  }

  func enterPin(_ pin: String) {
    Task { await viewModel.enterPin(pin) }
  }
}
