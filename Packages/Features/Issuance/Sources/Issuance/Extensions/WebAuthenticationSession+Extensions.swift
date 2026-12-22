// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import AuthenticationServices
import Foundation
import SwiftUI

extension WebAuthenticationSession {
  public var authenticator: WebAuthenticator {
    { request in
      do {
        return try await authenticate(
          using: request.url,
          callback: .customScheme(request.callbackScheme),
          preferredBrowserSession: .ephemeral,
          additionalHeaderFields: [:],
        )
      } catch  where error.isWebAuthCancellation {
        return nil
      }
    }
  }
}
