// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import ErrorReporting
import Foundation

@MainActor
@Observable
final class PidSetupViewModel {
  private let fetchOffer: () async throws -> String?
  private let onSubmit: (String) -> Void
  private(set) var caughtError: CaughtError?
  private(set) var isLoading = false

  var hasError: Bool {
    caughtError != nil
  }

  init(
    fetchOffer: @escaping () async throws -> String?,
    onSubmit: @escaping (String) -> Void,
  ) {
    self.fetchOffer = fetchOffer
    self.onSubmit = onSubmit
  }

  func fetchPid() async {
    guard !isLoading else {
      return
    }

    isLoading = true
    defer { isLoading = false }
    caughtError = nil
    do {
      guard let credentialOffer = try await fetchOffer() else {
        return
      }

      onSubmit(credentialOffer)
    } catch {
      caughtError = CaughtError(error)
    }
  }
}
