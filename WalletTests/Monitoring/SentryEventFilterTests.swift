// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation
import SentrySwift
import Testing

@testable import WalletDemo

@Suite("Sentry event filter")
struct SentryEventFilterTests {
  @Test func `free text and request fields are removed`() {
    let event = Event(level: .error)
    event.message = SentryMessage(formatted: "Failed for https://verifier.example")
    event.extra = ["issuer": "https://issuer.example"]
    event.modules = ["SomeModule": "1.0"]
    event.serverName = "Example iPhone"
    event.request = SentryRequest()

    let filtered = SentryEventFilter.filter(event)

    #expect(filtered.message == nil)
    #expect(filtered.extra == nil)
    #expect(filtered.modules == nil)
    #expect(filtered.serverName == nil)
    #expect(filtered.request == nil)
  }

  @Test func `only approved tags are kept`() {
    let event = Event(level: .error)
    event.tags = [
      "flow": "presentation",
      "flow.step": "submit",
      "gateway.operation": "getClientConfig",
      "gateway.trace_id": "4bf92f3577b34da6a3ce929d0e0e4736",
      "http.status_code": "503",
      "credential": "pid",
    ]

    let tags = SentryEventFilter.filter(event).tags

    #expect(
      tags?.keys.sorted() == [
        "flow",
        "flow.step",
        "gateway.operation",
        "gateway.trace_id",
        "http.status_code",
      ]
    )
  }

  @Test func `the transaction name of an error event is removed`() {
    let event = Event(level: .error)
    event.transaction = "PidDetailView"

    let filtered = SentryEventFilter.filter(event)

    #expect(filtered.transaction == nil)
  }

  @Test func `the transaction name of a transaction is kept`() {
    let event = Event(level: .info)
    event.type = "transaction"
    event.transaction = "App Start"

    let filtered = SentryEventFilter.filter(event)

    #expect(filtered.transaction == "App Start")
  }

  @Test func `only approved context keys are kept`() {
    let event = Event(level: .error)
    event.context = [
      "app": [
        "app_version": "0.0.21",
        "device_app_hash": "abc123",
        "view_names": ["PidDetailView"],
      ],
      "device": ["model": "iPhone15,2", "locale": "sv_SE", "battery_level": 80],
      "os": ["name": "iOS", "version": "18.4"],
    ]

    let context = SentryEventFilter.filter(event).context

    #expect(context?["app"]?.keys.sorted() == ["app_version"])
    #expect(context?["device"]?.keys.sorted() == ["model"])
    #expect(context?["os"]?.keys.sorted() == ["name", "version"])
  }

  @Test func `contexts that are not approved are removed`() {
    let event = Event(level: .error)
    event.context = [
      "culture": ["timezone": "Europe/Stockholm", "locale": "sv_SE"],
      "user info": [NSURLErrorFailingURLErrorKey: "https://verifier.example"],
    ]

    let context = SentryEventFilter.filter(event).context

    #expect(context?.isEmpty == true)
  }

  @Test func `an error exception keeps only its code`() {
    let mechanism = Mechanism(type: "NSError")
    mechanism.meta = MechanismContext()
    mechanism.meta?.error = SentryNSError(domain: "WalletDemo.GatewayError", code: 3)
    mechanism.desc = "problem(detail: \"Credential rejected by https://verifier.example\")"
    mechanism.data = [NSURLErrorFailingURLErrorKey: "https://verifier.example"]
    let exception = Exception(
      value: "Could not reach https://verifier.example (Code: 3)",
      type: "WalletDemo.GatewayError",
    )
    exception.mechanism = mechanism
    let event = Event(level: .error)
    event.exceptions = [exception]

    let filtered = SentryEventFilter.filter(event).exceptions?.first

    #expect(filtered?.value == "Code: 3")
    #expect(filtered?.type == "WalletDemo.GatewayError")
    #expect(filtered?.mechanism?.desc == nil)
    #expect(filtered?.mechanism?.data == nil)
    #expect(filtered?.mechanism?.meta?.error?.code == 3)
  }

  @Test func `an exception without an error code loses its value`() {
    let exception = Exception(
      value: "Fatal error: unexpected issuer https://issuer.example",
      type: "SIGTRAP",
    )
    exception.mechanism = Mechanism(type: "signal")
    let event = Event(level: .fatal)
    event.exceptions = [exception]

    let filtered = SentryEventFilter.filter(event).exceptions?.first

    #expect(filtered?.value == nil)
    #expect(filtered?.type == "SIGTRAP")
  }
}
