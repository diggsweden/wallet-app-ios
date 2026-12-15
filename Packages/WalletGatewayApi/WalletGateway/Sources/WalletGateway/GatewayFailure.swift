// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation

public struct GatewayFailure: Sendable, Equatable {
  public let operationID: String
  public let statusCode: Int
  public let traceId: String
}
