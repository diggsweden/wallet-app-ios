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
}
