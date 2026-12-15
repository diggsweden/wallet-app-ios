// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation
import HTTPTypes
import Testing

@testable import WalletGateway

@Suite("TraceContextMiddleware")
struct TraceContextMiddlewareTests {
  private let baseURL: URL

  init() throws {
    baseURL = try #require(URL(string: "https://gateway.example"))
  }

  @Test func `a request gets a W3C traceparent header`() async throws {
    let traceparent = try await sendRequest()

    #expect(traceparent.wholeMatch(of: #/00-[0-9a-f]{32}-[0-9a-f]{16}-01/#) != nil)
    #expect(!traceparent.contains("-00000000000000000000000000000000-"))
    #expect(!traceparent.contains("-0000000000000000-"))
  }

  @Test func `every request gets its own trace id`() async throws {
    let first = try await sendRequest()
    let second = try await sendRequest()

    #expect(traceId(of: first) != traceId(of: second))
  }

  private func sendRequest() async throws -> String {
    var forwarded: HTTPRequest?
    _ = try await TraceContextMiddleware()
      .intercept(
        HTTPRequest(method: .get, scheme: "https", authority: "gateway.example", path: "/"),
        body: nil,
        baseURL: baseURL,
        operationID: "getClientConfig",
      ) { request, body, _ in
        forwarded = request
        return (HTTPResponse(status: .ok), body)
      }
    let request = try #require(forwarded)
    return try #require(request.headerFields[try #require(HTTPField.Name("traceparent"))])
  }

  private func traceId(of traceparent: String) -> Substring {
    traceparent.split(separator: "-")[1]
  }
}
