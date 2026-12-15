// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation
import HTTPTypes
import OpenAPIRuntime

struct TraceContextMiddleware: ClientMiddleware {
  let onServerError: @Sendable (GatewayFailure) -> Void

  func intercept(
    _ request: HTTPRequest,
    body: HTTPBody?,
    baseURL: URL,
    operationID: String,
    next: (HTTPRequest, HTTPBody?, URL) async throws -> (HTTPResponse, HTTPBody?),
  ) async throws -> (HTTPResponse, HTTPBody?) {
    let traceId = Self.randomHex(length: 32)
    var request = request
    request.setHeader("traceparent", "00-\(traceId)-\(Self.randomHex(length: 16))-01")

    let (response, responseBody) = try await next(request, body, baseURL)

    if (500 ... 599).contains(response.status.code) {
      onServerError(
        GatewayFailure(
          operationID: operationID,
          statusCode: response.status.code,
          traceId: traceId,
        )
      )
    }

    return (response, responseBody)
  }

  private static func randomHex(length: Int) -> String {
    String(UUID().uuidString.replacingOccurrences(of: "-", with: "").lowercased().prefix(length))
  }
}
