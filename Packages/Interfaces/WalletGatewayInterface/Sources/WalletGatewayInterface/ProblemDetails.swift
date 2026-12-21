// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import ErrorReportingInterface

public struct ProblemParameter: Sendable {
  public let property: String?
  public let reason: String?
  public let value: String?

  public init(property: String? = nil, reason: String? = nil, value: String? = nil) {
    self.property = property
    self.reason = reason
    self.value = value
  }
}

public struct ProblemDetails: Sendable, ErrorDetailsProviding {
  public let status: Int
  public let type: String?
  public let title: String?
  public let detail: String?
  public let instance: String?
  public let transactionId: String?
  public let invalidParameters: [ProblemParameter]?

  public init(
    status: Int,
    type: String? = nil,
    title: String? = nil,
    detail: String? = nil,
    instance: String? = nil,
    transactionId: String? = nil,
    invalidParameters: [ProblemParameter]? = nil,
  ) {
    self.status = status
    self.type = type
    self.title = title
    self.detail = detail
    self.instance = instance
    self.transactionId = transactionId
    self.invalidParameters = invalidParameters
  }

  public var errorDetails: ErrorDetails {
    ErrorDetails(code: String(status), endpoint: instance, traceId: transactionId)
  }
}
