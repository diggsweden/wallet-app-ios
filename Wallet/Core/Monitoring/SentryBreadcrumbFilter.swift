// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation
import SentrySwift

enum SentryBreadcrumbFilter {
  private static let allowedDataKeys: [String: Set<String>] = [
    "app.lifecycle": ["state"],
    "ui.lifecycle": ["screen"],
    "device.event": ["action"],
    "device.orientation": ["position"],
    "device.connectivity": ["connectivity"],
  ]

  private static let droppedDeviceActions: Set<String> = [
    "BATTERY_STATE_CHANGE", "TIMEZONE_CHANGE",
  ]

  static func filter(_ breadcrumb: Breadcrumb, gatewayHost: String?) -> Breadcrumb? {
    if breadcrumb.category == "http" {
      return filterHttp(breadcrumb, gatewayHost: gatewayHost)
    }
    guard let allowedKeys = allowedDataKeys[breadcrumb.category] else {
      return nil
    }
    if let action = breadcrumb.data?["action"] as? String, droppedDeviceActions.contains(action) {
      return nil
    }
    breadcrumb.message = nil
    removeData(from: breadcrumb, except: allowedKeys)
    return breadcrumb
  }

  private static func filterHttp(_ breadcrumb: Breadcrumb, gatewayHost: String?) -> Breadcrumb? {
    guard
      let gatewayHost,
      let url = (breadcrumb.data?["url"] as? String).flatMap(URLComponents.init(string:)),
      url.host == gatewayHost
    else {
      return nil
    }
    breadcrumb.message = nil
    removeData(from: breadcrumb, except: ["method", "status_code"])
    breadcrumb.setData(value: url.path, key: "path")
    return breadcrumb
  }

  private static func removeData(from breadcrumb: Breadcrumb, except allowedKeys: Set<String>) {
    guard let data = breadcrumb.data else {
      return
    }
    for key in data.keys where !allowedKeys.contains(key) {
      breadcrumb.setData(value: nil, key: key)
    }
  }
}
