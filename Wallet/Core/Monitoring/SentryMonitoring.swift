// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation
import SentrySwift
import WalletGateway
import WalletGatewayInterface
import WalletNetworking

enum SentryMonitoring {
  enum Flow: String {
    case onboarding
    case issuance
    case presentation
  }

  private static var appStartSampleRate: Double {
    #if DEBUG
      1.0
    #else
      0.1
    #endif
  }

  static func start() {
    SentrySDK.start { options in
      options.dsn = AppConfig.sentryDsn
      options.environment = AppConfig.sentryEnvironment
      options.sendDefaultPii = false
      options.enableAutoSessionTracking = true

      options.attachScreenshot = false
      options.attachViewHierarchy = false
      options.sessionReplay.sessionSampleRate = 0
      options.sessionReplay.onErrorSampleRate = 0

      options.enableStandaloneAppStartTracing = true
      options.tracesSampler = { context in
        let isAppStart = context.transactionContext.operation == "app.start"
        return NSNumber(value: isAppStart ? appStartSampleRate : 0)
      }
      options.enableUIViewControllerTracing = false
      options.enableUserInteractionTracing = false
      options.enableNetworkTracking = false
      options.enableFileIOTracing = false
      options.enableCoreDataTracing = false
      options.tracePropagationTargets = []

      options.enableCaptureFailedRequests = false

      options.beforeSend = { event in
        SentryEventFilter.filter(event)
      }
      options.beforeBreadcrumb = { breadcrumb in
        SentryBreadcrumbFilter.filter(breadcrumb, gatewayHost: AppConfig.apiBaseUrl.host())
      }
      options.beforeSendLog = { log in
        SentryLogFilter.filter(log)
      }
    }
  }

  static func report(_ error: Error, flow: Flow, step: String) {
    SentrySDK.capture(error: error) { scope in
      scope.setTag(value: flow.rawValue, key: "flow")
      scope.setTag(value: step, key: "flow.step")
      if let statusCode = statusCode(of: error) {
        scope.setTag(value: String(statusCode), key: "http.status_code")
      }
    }
  }

  static func statusCode(of error: Error) -> Int? {
    switch error {
      case let GatewayError.problem(details), let SessionError.problem(details):
        details.status

      case let HTTPError.http(response, _):
        response.statusCode

      default:
        nil
    }
  }

  static func report(_ failure: GatewayFailure) {
    let error = NSError(domain: "GatewayRequestFailed", code: failure.statusCode)
    SentrySDK.capture(error: error) { scope in
      scope.setTag(value: failure.operationID, key: "gateway.operation")
      scope.setTag(value: failure.traceId, key: "gateway.trace_id")
      scope.setTag(value: String(failure.statusCode), key: "http.status_code")
      scope.setFingerprint(["gateway", failure.operationID, String(failure.statusCode)])
    }
  }
}
