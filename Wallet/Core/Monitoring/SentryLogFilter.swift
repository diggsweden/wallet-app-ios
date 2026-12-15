// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation
import SentrySwift

enum SentryLogFilter {
  private static let allowedAttributes: Set<String> = [
    "sentry.sdk.name",
    "sentry.sdk.version",
    "sentry.environment",
    "sentry.release",
    "os.name",
    "os.version",
    "device.brand",
    "device.family",
    "device.model",
    "user.id",
  ]

  static func filter(_ log: SentryLog) -> SentryLog? {
    guard log.attributes["sentry.message.template"] == nil else {
      return nil
    }
    log.attributes = log.attributes.filter { key, _ in
      allowedAttributes.contains(key)
    }
    return log
  }
}
