// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation
import Testing
import WalletGatewayInterface
import WalletNetworking

@testable import WalletDemo

@Suite("Sentry monitoring")
struct SentryMonitoringTests {
  @Test func `a gateway problem reports its status`() {
    let error = GatewayError.problem(ProblemDetails(status: 401))

    #expect(SentryMonitoring.statusCode(of: error) == 401)
  }

  @Test func `a session problem reports its status`() {
    let error = SessionError.problem(ProblemDetails(status: 503))

    #expect(SentryMonitoring.statusCode(of: error) == 503)
  }

  @Test func `an http error reports the response status`() throws {
    let url = try #require(URL(string: "https://issuer.example/credential"))
    let response = try #require(
      HTTPURLResponse(url: url, statusCode: 502, httpVersion: nil, headerFields: nil)
    )

    #expect(SentryMonitoring.statusCode(of: HTTPError.http(response: response, body: nil)) == 502)
  }

  @Test func `an error without a response has no status`() {
    #expect(SentryMonitoring.statusCode(of: GatewayError.asyncOperationTimeout) == nil)
  }
}
