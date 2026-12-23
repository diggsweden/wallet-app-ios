// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import CredentialInterfaces
import Foundation

public struct DashboardActions {
  let onOpenSettings: () -> Void
  let onAddDocument: () -> Void
  let onScan: () -> Void
  let onOpenCredential: (SavedCredential) -> Void

  public init(
    onOpenSettings: @escaping () -> Void,
    onAddDocument: @escaping () -> Void,
    onScan: @escaping () -> Void,
    onOpenCredential: @escaping (SavedCredential) -> Void,
  ) {
    self.onOpenSettings = onOpenSettings
    self.onAddDocument = onAddDocument
    self.onScan = onScan
    self.onOpenCredential = onOpenCredential
  }
}
