// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import ErrorReporting

public enum IssuanceState: Sendable {
  case idle
  case step(IssuanceStep)
  case failed(at: IssuanceStep, CaughtError)

  public var activeStep: IssuanceStep? {
    guard case let .step(step) = self else {
      return nil
    }

    return step
  }
}
