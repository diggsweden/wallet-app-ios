// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation
import WalletMacros

enum AppConfig {
  static var apiBaseUrl: URL {
    #if LOCALHOST
      #URL("http://localhost:8082/wallet-client-gateway")
    #else
      #URL("https://client-gateway.provider.pub.testplattformen.wallet.digg.se")
    #endif
  }

  static var pidIssuerUrl: URL {
    #if LOCALHOST
      #URL("https://localhost/pid-issuer")
    #else
      #URL("https://pid-issuer.interop.pub.testplattformen.wallet.digg.se/pid-issuer")
    #endif
  }

  static var apiKey: String {
    Bundle.main.object(forInfoDictionaryKey: "API_KEY") as? String ?? ""
  }

  static let sentryDsn =
    // swiftlint:disable:next line_length
    "https://3b2f6d34b6388fa225e6d7c8c8b73f91@o4512605861838848.ingest.de.sentry.io/4512605908172880"

  static var sentryEnvironment: String {
    #if LOCALHOST
      "localhost"
    #elseif DEBUG
      "debug"
    #else
      "release"
    #endif
  }
}
