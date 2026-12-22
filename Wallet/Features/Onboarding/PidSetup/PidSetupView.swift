// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import AuthenticationServices
import DesignSystem
import ErrorReporting
import SwiftUI
import UIComponents

struct PidSetupView: View {
  @State private var viewModel: PidSetupViewModel
  @Environment(\.webAuthenticationSession) private var webAuthSession

  init(onSubmit: @escaping (String) -> Void) {
    _viewModel = State(wrappedValue: PidSetupViewModel(onSubmit: onSubmit))
  }

  var body: some View {
    ZStack {
      if let caught = viewModel.caughtError {
        errorView(caught: caught)
          .transition(.opacity)
      } else {
        content
          .transition(.opacity)
      }
    }
    .animation(.default, value: viewModel.hasError)
  }

  private var content: some View {
    VStack(spacing: 0) {
      Image(.penPaper)
        .resizable()
        .frame(width: 92, height: 92)
        .padding(.bottom, 50)
        .accessibilityHidden(true)

      VStack(alignment: .leading, spacing: 12) {
        Text("Varför?")
          .textStyle(.h5)

        Text(
          // swiftlint:disable:next line_length
          "För att kunna använda plånboken behöver vi hämta uppgifter om dig. Uppgifterna som hämtas används som ett id-kort."
        )
      }

      Spacer()

      button
    }
  }

  private func errorView(caught: CaughtError) -> some View {
    ErrorView(
      model: .init(
        primaryButton: .init(
          label: "Försök igen",
          accessibilityHint: "Använd knappen för att försöka igen",
          action: {
            Task { await viewModel.fetchPid(authenticate: webAuthSession.authenticator) }
          },
        ),
        errorInfo: caught.errorInfo,
      )
    )
  }

  @ViewBuilder
  private var button: some View {
    // TODO: ProgressView in label while loading
    PrimaryButton("Begär personuppgifter", icon: "arrow.up.forward.app") {
      Task {
        await viewModel.fetchPid(authenticate: webAuthSession.authenticator)
      }
    }
    .padding(.horizontal, 16)
  }
}

#Preview {
  PidSetupView { _ in }.themed
}
