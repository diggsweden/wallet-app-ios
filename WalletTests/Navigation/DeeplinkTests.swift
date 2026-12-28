// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation
import Testing

@testable import WalletDemo

struct DeeplinkTests {
  @Test(arguments: ["openid-credential-offer", "haip-vci"])
  func `issuance schemes open an issuance deeplink`(scheme: String) throws {
    let url = try #require(URL(string: "\(scheme)://offer?credential_offer_uri=x"))

    guard case let .issuance(opened) = Deeplink(url) else {
      Issue.record("expected an issuance deeplink for \(scheme)")
      return
    }
    #expect(opened == url)
  }

  @Test(arguments: ["openid4vp", "eudi-openid4vp", "haip-vp"])
  func `presentation schemes open a presentation deeplink`(scheme: String) throws {
    let url = try #require(URL(string: "\(scheme)://authorize?client_id=x"))

    guard case let .presentation(opened) = Deeplink(url) else {
      Issue.record("expected a presentation deeplink for \(scheme)")
      return
    }
    #expect(opened == url)
  }

  @Test(arguments: ["https://example.com", "mailto:someone@example.com", "example"])
  func `other urls are not deeplinks`(string: String) throws {
    let url = try #require(URL(string: string))

    #expect(Deeplink(url) == nil)
  }
}
