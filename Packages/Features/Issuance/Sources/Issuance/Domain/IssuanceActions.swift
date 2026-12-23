// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import CredentialInterfaces
import Foundation

public struct IssuanceActions {
  let onSaveCredential: (SavedCredential) async throws -> Void
  let onComplete: () async throws -> Void
  let onDismiss: () async -> Void

  public init(
    onSaveCredential: @escaping (SavedCredential) async throws -> Void,
    onComplete: @escaping () async throws -> Void,
    onDismiss: @escaping () async -> Void,
  ) {
    self.onSaveCredential = onSaveCredential
    self.onComplete = onComplete
    self.onDismiss = onDismiss
  }
}
