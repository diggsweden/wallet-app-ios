// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Testing
import WalletGatewayInterface

@Suite("Gateway error details")
struct GatewayErrorDetailsTests {
  private let problem = ProblemDetails(
    status: 500,
    title: "Internal Server Error",
    instance: "/v0/accounts",
    transactionId: "txn-123",
  )

  @Test("gateway problem provides its status, endpoint and transaction id")
  func gatewayProblem() {
    let details = GatewayError.problem(problem).errorDetails

    #expect(details.code == "500")
    #expect(details.message == nil)
    #expect(details.endpoint == "/v0/accounts")
    #expect(details.traceId == "txn-123")
  }

  @Test("session problem provides its status, endpoint and transaction id")
  func sessionProblem() {
    let details = SessionError.problem(problem).errorDetails

    #expect(details.code == "500")
    #expect(details.message == nil)
    #expect(details.endpoint == "/v0/accounts")
    #expect(details.traceId == "txn-123")
  }

  @Test("gateway unauthorized provides no details")
  func gatewayUnauthorized() {
    let details = GatewayError.unauthorized.errorDetails

    #expect(details.code == nil)
    #expect(details.endpoint == nil)
    #expect(details.traceId == nil)
  }
}
