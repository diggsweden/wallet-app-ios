// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import AuthenticationServices
import Issuance
import SwiftUI
import UIComponents

struct IssuanceActionBar: ViewModifier {
  let step: IssuanceStep?
  let onLogin: (_ authenticate: @escaping WebAuthenticator) async -> Void
  let onComplete: () async -> Void
  @Environment(\.webAuthenticationSession) private var webAuthSession

  func body(content: Content) -> some View {
    content.primaryActionBar(
      model: PrimaryBarModel.issuance(
        step: step,
        onLogin: { await onLogin(webAuthSession.authenticator) },
        onComplete: onComplete,
      )
    )
  }
}

extension PrimaryBarModel {
  @MainActor
  static func issuance(
    step: IssuanceStep?,
    onLogin: @escaping () async -> Void,
    onComplete: @escaping () async -> Void,
  ) -> PrimaryBarModel? {
    switch step {
      case .preparingToAuthorize:
        PrimaryBarModel("Logga in") {
          Task { await onLogin() }
        }

      case .awaitingCompletion, .complete:
        PrimaryBarModel("Fortsätt") {
          Task { await onComplete() }
        }

      default:
        nil
    }
  }
}

extension View {
  func issuanceActionBar(
    step: IssuanceStep?,
    onLogin: @escaping (_ authenticate: @escaping WebAuthenticator) async -> Void,
    onComplete: @escaping () async -> Void,
  ) -> some View {
    modifier(IssuanceActionBar(step: step, onLogin: onLogin, onComplete: onComplete))
  }
}
