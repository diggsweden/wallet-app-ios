// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation

public struct OnboardingIssuanceActions {
  let fetchPidOffer: () async throws -> String?
  let onStartIssuance:
    (_ credentialOfferUri: String, _ onCancel: @escaping () async -> Void) -> Void

  public init(
    fetchPidOffer: @escaping () async throws -> String?,
    onStartIssuance:
      @escaping (
        _ credentialOfferUri: String,
        _ onCancel: @escaping () async -> Void,
      ) -> Void,
  ) {
    self.fetchPidOffer = fetchPidOffer
    self.onStartIssuance = onStartIssuance
  }
}
