// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation
import HTTPTypes
import OpenAPIRuntime

struct TraceContextMiddleware: ClientMiddleware {
  func intercept(
    _ request: HTTPRequest,
    body: HTTPBody?,
    baseURL: URL,
    operationID: String,
    next: (HTTPRequest, HTTPBody?, URL) async throws -> (HTTPResponse, HTTPBody?),
  ) async throws -> (HTTPResponse, HTTPBody?) {
    var request = request
    request.setHeader("traceparent", Self.makeTraceparent())
    return try await next(request, body, baseURL)
  }

  private static func makeTraceparent() -> String {
    "00-\(randomHex(length: 32))-\(randomHex(length: 16))-01"
  }

  private static func randomHex(length: Int) -> String {
    String(UUID().uuidString.replacingOccurrences(of: "-", with: "").lowercased().prefix(length))
  }
}
