// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation
import SentrySwift

enum SentryEventFilter {
  private static let allowedContextKeys: [String: Set<String>] = [
    "app": [
      "app_identifier",
      "app_version",
      "app_build",
      "build_type",
      "in_foreground",
      "start_type",
    ],
    "device": [
      "family",
      "model",
      "model_id",
      "arch",
      "simulator",
      "memory_size",
      "free_memory",
      "usable_memory",
      "storage_size",
      "free_storage",
    ],
    "os": [
      "name",
      "version",
      "build",
      "rooted",
    ],
    "trace": [
      "trace_id",
      "span_id",
      "parent_span_id",
      "op",
      "origin",
      "status",
      "type",
    ],
    "flags": ["values"],
  ]

  private static let allowedTags: Set<String> = [
    "flow",
    "flow.step",
    "gateway.operation",
    "gateway.trace_id",
    "http.status_code",
  ]

  static func filter(_ event: Event) -> Event {
    event.message = nil
    event.extra = nil
    event.modules = nil
    event.serverName = nil
    event.request = nil
    event.tags = event.tags?
      .filter { key, _ in
        allowedTags.contains(key)
      }
    if event.type != "transaction" {
      event.transaction = nil
    }
    event.context = allowedContexts(from: event.context)
    for exception in event.exceptions ?? [] {
      exception.value = errorCode(of: exception)
      exception.mechanism?.desc = nil
      exception.mechanism?.data = nil
    }
    return event
  }

  private static func allowedContexts(
    from context: [String: [String: Any]]?
  ) -> [String: [String: Any]]? {
    guard let context else {
      return nil
    }
    var filtered: [String: [String: Any]] = [:]
    for (name, values) in context {
      guard let allowedKeys = allowedContextKeys[name] else {
        continue
      }
      filtered[name] = values.filter { key, _ in
        allowedKeys.contains(key)
      }
    }
    return filtered
  }

  private static func errorCode(of exception: Exception) -> String? {
    guard let error = exception.mechanism?.meta?.error else {
      return nil
    }
    return "Code: \(error.code)"
  }
}
