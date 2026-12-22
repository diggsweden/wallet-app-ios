// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation
import Testing
import WalletMacros

@testable import WalletNetworking

@Suite("HTTPError details")
struct HTTPErrorDetailsTests {
  private let url = #URL("https://issuer.example.com/token")

  private func makeResponse(status: Int) throws -> HTTPURLResponse {
    try #require(
      HTTPURLResponse(url: url, statusCode: status, httpVersion: "HTTP/1.1", headerFields: nil)
    )
  }

  @Test("http error provides the status and url and surfaces the server's OAuth message")
  func httpError() throws {
    let body = Data(#"{"error":"invalid_grant","error_description":"expired"}"#.utf8)
    let details = HTTPError.http(response: try makeResponse(status: 400), body: body).errorDetails

    #expect(details.code == "400")
    #expect(details.message == "invalid_grant: expired")
    #expect(details.endpoint == "issuer.example.com/token")
    #expect(details.traceId == nil)
  }

  @Test("http error without an OAuth body provides no message")
  func httpErrorWithoutBody() throws {
    let details = HTTPError.http(response: try makeResponse(status: 503), body: nil).errorDetails

    #expect(details.code == "503")
    #expect(details.message == nil)
    #expect(details.endpoint == "issuer.example.com/token")
  }

  @Test("transport error provides only the url")
  func transportError() {
    let details = HTTPError.transport(underlying: URLError(.timedOut), url: url).errorDetails

    #expect(details.code == nil)
    #expect(details.message == nil)
    #expect(details.endpoint == "issuer.example.com/token")
  }
}
