// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation
import SentrySwift
import Testing

@testable import WalletDemo

@Suite("Sentry breadcrumb filter")
struct SentryBreadcrumbFilterTests {
  private let gatewayHost = "client-gateway.example"

  @Test func `a gateway request keeps only method, status code and path`() {
    let breadcrumb = makeBreadcrumb(
      category: "http",
      data: [
        "url": "https://client-gateway.example/v0/accounts",
        "method": "POST",
        "status_code": 500,
        "http.query": "nonce=abc",
        "request_body_size": 512,
      ],
    )

    let filtered = SentryBreadcrumbFilter.filter(breadcrumb, gatewayHost: gatewayHost)

    #expect(filtered?.data?.keys.sorted() == ["method", "path", "status_code"])
    #expect(filtered?.data?["path"] as? String == "/v0/accounts")
  }

  @Test func `a request to another host is dropped`() {
    let breadcrumb = makeBreadcrumb(
      category: "http",
      data: ["url": "https://verifier.example/request", "method": "GET"],
    )

    #expect(SentryBreadcrumbFilter.filter(breadcrumb, gatewayHost: gatewayHost) == nil)
  }

  @Test func `a request is dropped when the gateway host is unknown`() {
    let breadcrumb = makeBreadcrumb(
      category: "http",
      data: ["url": "https://client-gateway.example/v0/accounts"],
    )

    #expect(SentryBreadcrumbFilter.filter(breadcrumb, gatewayHost: nil) == nil)
  }

  @Test func `a tap is dropped`() {
    let breadcrumb = makeBreadcrumb(category: "touch", data: ["title": "Dela personuppgifter"])
    breadcrumb.message = "didTapShare:"

    #expect(SentryBreadcrumbFilter.filter(breadcrumb, gatewayHost: gatewayHost) == nil)
  }

  @Test func `an unknown category is dropped`() {
    let breadcrumb = makeBreadcrumb(category: "default")
    breadcrumb.message = "Presented credential from https://issuer.example"

    #expect(SentryBreadcrumbFilter.filter(breadcrumb, gatewayHost: gatewayHost) == nil)
  }

  @Test func `a screen change keeps the screen but not its title`() {
    let breadcrumb = makeBreadcrumb(
      category: "ui.lifecycle",
      data: ["screen": "UIHostingController<AnyView>", "title": "Personal ID"],
    )

    let filtered = SentryBreadcrumbFilter.filter(breadcrumb, gatewayHost: gatewayHost)

    #expect(filtered?.data?.keys.sorted() == ["screen"])
  }

  @Test func `a lifecycle change keeps its state and loses its message`() {
    let breadcrumb = makeBreadcrumb(category: "app.lifecycle", data: ["state": "background"])
    breadcrumb.message = "Some text"

    let filtered = SentryBreadcrumbFilter.filter(breadcrumb, gatewayHost: gatewayHost)

    #expect(filtered?.message == nil)
    #expect(filtered?.data?["state"] as? String == "background")
  }

  @Test(arguments: ["BATTERY_STATE_CHANGE", "TIMEZONE_CHANGE"])
  func `battery and time zone events are dropped`(action: String) {
    let breadcrumb = makeBreadcrumb(
      category: "device.event",
      data: ["action": action, "level": 80, "current_seconds_from_gmt": 3600],
    )

    #expect(SentryBreadcrumbFilter.filter(breadcrumb, gatewayHost: gatewayHost) == nil)
  }

  @Test func `a memory warning keeps only its action`() {
    let breadcrumb = makeBreadcrumb(
      category: "device.event",
      level: .warning,
      data: ["action": "LOW_MEMORY", "extra": "value"],
    )

    let filtered = SentryBreadcrumbFilter.filter(breadcrumb, gatewayHost: gatewayHost)

    #expect(filtered?.data?.keys.sorted() == ["action"])
  }

  private func makeBreadcrumb(
    category: String,
    level: SentryLevel = .info,
    data: [String: Any] = [:],
  ) -> Breadcrumb {
    let breadcrumb = Breadcrumb(level: level, category: category)
    for (key, value) in data {
      breadcrumb.setData(value: value, key: key)
    }
    return breadcrumb
  }
}
