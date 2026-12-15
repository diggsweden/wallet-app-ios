// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation
import SentrySwift
import Testing

@testable import WalletDemo

@Suite("Sentry log filter")
struct SentryLogFilterTests {
  @Test func `a log with a fixed message is kept`() {
    let log = SentryLog(level: .error, body: "Issuance failed at token request")

    let filtered = SentryLogFilter.filter(log)

    #expect(filtered?.body == "Issuance failed at token request")
  }

  @Test func `a log that used string interpolation is dropped`() {
    let log = SentryLog(
      level: .error,
      body: "Issuance failed for https://issuer.example",
      attributes: [
        "sentry.message.template": .init(string: "Issuance failed for {0}"),
        "sentry.message.parameter.0": .init(string: "https://issuer.example"),
      ],
    )

    #expect(SentryLogFilter.filter(log) == nil)
  }

  @Test func `only approved attributes are kept`() {
    let log = SentryLog(
      level: .info,
      body: "Onboarding finished",
      attributes: [
        "sentry.release": .init(string: "se.digg.wallet.demo@0.0.21+1"),
        "device.model": .init(string: "iPhone15,2"),
        "user.id": .init(string: "installation-id"),
        "user.email": .init(string: "someone@example.com"),
        "credential_type": .init(string: "pid"),
      ],
    )

    let filtered = SentryLogFilter.filter(log)

    #expect(filtered?.attributes.keys.sorted() == ["device.model", "sentry.release", "user.id"])
  }
}
