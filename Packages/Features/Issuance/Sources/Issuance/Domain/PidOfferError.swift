// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation

public enum PidOfferError: LocalizedError {
  case missingCredentialOffer

  public var errorDescription: String? {
    switch self {
      case .missingCredentialOffer:
        "Kunde inte hämta ID-handling"
    }
  }
}
