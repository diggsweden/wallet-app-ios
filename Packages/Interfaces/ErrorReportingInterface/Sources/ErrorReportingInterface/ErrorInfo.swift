// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation

public struct ErrorInfo: Sendable {
  public let code: String?
  public let message: String?
  public let endpoint: String?
  public let traceId: String?
  public let appVersion: String?
  public let timestamp: String?
  public let iosVersion: String?
  public let deviceModel: String?
  public let network: String?

  public init(
    code: String? = nil,
    message: String? = nil,
    endpoint: String? = nil,
    traceId: String? = nil,
    appVersion: String? = nil,
    timestamp: String? = nil,
    iosVersion: String? = nil,
    deviceModel: String? = nil,
    network: String? = nil,
  ) {
    self.code = code
    self.message = message
    self.endpoint = endpoint
    self.traceId = traceId
    self.appVersion = appVersion
    self.timestamp = timestamp
    self.iosVersion = iosVersion
    self.deviceModel = deviceModel
    self.network = network
  }
}
