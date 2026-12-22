// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import ErrorReportingInterface
import Foundation

public struct CaughtError: Equatable, Sendable {
  public let code: String?
  public let message: String?
  public let endpoint: String?
  public let traceId: String?
  public let occurredAt: Date

  public init(
    _ error: Error,
    at occurredAt: Date = Date(),
    file: String = #fileID,
    line: Int = #line,
  ) {
    let details = (error as? any ErrorDetailsProviding)?.errorDetails

    self.code = details?.code
    self.message = details?.message ?? error.message
    self.endpoint = details?.endpoint
    self.traceId = details?.traceId ?? "app-trace - \(file):\(line)"
    self.occurredAt = occurredAt
  }
}
