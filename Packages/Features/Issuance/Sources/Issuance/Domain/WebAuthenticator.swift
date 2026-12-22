// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation

public struct WebAuthRequest: Sendable {
  public let url: URL
  public let callbackScheme: String

  public init(url: URL, callbackScheme: String) {
    self.url = url
    self.callbackScheme = callbackScheme
  }
}

/// Returns the callback URL, or `nil` if the user cancelled the web session.
public typealias WebAuthenticator = @MainActor (WebAuthRequest) async throws -> URL?
