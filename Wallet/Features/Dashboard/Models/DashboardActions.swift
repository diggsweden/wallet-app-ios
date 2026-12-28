// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import CredentialInterfaces
import Foundation

struct DashboardActions {
  let onOpenSettings: () -> Void
  let onScan: () -> Void
  let onOpenCredential: (SavedCredential) -> Void
}
