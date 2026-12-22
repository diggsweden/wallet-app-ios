// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import ErrorReportingInterface
import Foundation

extension HTTPError {
  public var errorDetails: ErrorDetails {
    switch self {
      case let .http(response, body):
        ErrorDetails(
          code: String(response.statusCode),
          message: Self.serverMessage(from: body),
          endpoint: response.url.map(Self.hostPath),
        )

      case let .transport(_, url),
        let .decoding(_, url),
        let .invalidResponse(url):
        ErrorDetails(endpoint: url.map(Self.hostPath))
    }
  }

  private static func hostPath(_ url: URL) -> String {
    url.host.map { $0 + url.path } ?? url.path
  }

  private static func serverMessage(from body: Data?) -> String? {
    guard
      let body,
      let json = try? JSONSerialization.jsonObject(with: body) as? [String: Any]
    else {
      return nil
    }

    let error = json["error"] as? String
    let description = json["error_description"] as? String
    let message = [error, description].compactMap(\.self).joined(separator: ": ")
    return message.isEmpty ? nil : message
  }
}
