// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import ErrorReporting

enum PresentationPhase: Equatable {
  case loading
  case error(CaughtError)
  case review
  case pin
  case sending
  case success
}
