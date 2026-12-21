// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

public struct ErrorDetails: Equatable, Sendable {
  public let code: String?
  public let message: String?
  public let endpoint: String?
  public let traceId: String?

  public init(
    code: String? = nil,
    message: String? = nil,
    endpoint: String? = nil,
    traceId: String? = nil,
  ) {
    self.code = code
    self.message = message
    self.endpoint = endpoint
    self.traceId = traceId
  }
}
