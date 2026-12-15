// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation
import HTTPTypes
import Testing
import os

@testable import WalletGateway

@Suite("TraceContextMiddleware")
struct TraceContextMiddlewareTests {
  private let baseURL: URL

  init() throws {
    baseURL = try #require(URL(string: "https://gateway.example"))
  }

  @Test func `a request gets a W3C traceparent header`() async throws {
    let traceparent = try await sendRequest(status: .ok).traceparent

    #expect(traceparent.wholeMatch(of: #/00-[0-9a-f]{32}-[0-9a-f]{16}-01/#) != nil)
    #expect(!traceparent.contains("-00000000000000000000000000000000-"))
    #expect(!traceparent.contains("-0000000000000000-"))
  }

  @Test func `every request gets its own trace id`() async throws {
    let first = try await sendRequest(status: .ok).traceparent
    let second = try await sendRequest(status: .ok).traceparent

    #expect(traceId(of: first) != traceId(of: second))
  }

  @Test func `a server error is reported with the request's trace id`() async throws {
    let (traceparent, failures) = try await sendRequest(status: .serviceUnavailable)

    #expect(
      failures == [
        GatewayFailure(
          operationID: "getClientConfig",
          statusCode: 503,
          traceId: String(traceId(of: traceparent)),
        )
      ]
    )
  }

  @Test(arguments: [HTTPResponse.Status.ok, .notFound, .forbidden])
  func `a response below 500 is not reported`(status: HTTPResponse.Status) async throws {
    let failures = try await sendRequest(status: status).failures

    #expect(failures.isEmpty)
  }

  private func sendRequest(
    status: HTTPResponse.Status
  ) async throws -> (traceparent: String, failures: [GatewayFailure]) {
    let reported = OSAllocatedUnfairLock(initialState: [GatewayFailure]())
    let middleware = TraceContextMiddleware { failure in
      reported.withLock { failures in
        failures.append(failure)
      }
    }
    var forwarded: HTTPRequest?
    _ = try await middleware.intercept(
      HTTPRequest(method: .get, scheme: "https", authority: "gateway.example", path: "/"),
      body: nil,
      baseURL: baseURL,
      operationID: "getClientConfig",
    ) { request, body, _ in
      forwarded = request
      return (HTTPResponse(status: status), body)
    }
    let request = try #require(forwarded)
    let traceparent = try #require(
      request.headerFields[try #require(HTTPField.Name("traceparent"))]
    )
    return (traceparent, reported.withLock { failures in failures })
  }

  private func traceId(of traceparent: String) -> Substring {
    traceparent.split(separator: "-")[1]
  }
}
