// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation
import SentrySwift

enum SentryMonitoring {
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
}
