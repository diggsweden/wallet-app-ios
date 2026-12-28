// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation
import Testing
import WalletMacros
import WalletNetworking
import WalletNetworkingTestSupport

@testable import Issuance

@MainActor
struct PidOfferFetcherTests {
  private let issuerUrl = #URL("https://issuer.example/pid-issuer")
  private let redirect = #URL("openid-credential-offer://?credential_offer=%7B%22a%22%3A1%7D")

  @MainActor
  private final class Browser {
    private(set) var requests: [WebAuthRequest] = []
    private let result: URL?

    init(returning result: URL?) {
      self.result = result
    }

    var authenticator: WebAuthenticator {
      { request in
        self.requests.append(request)
        return self.result
      }
    }
  }

  private struct Unreachable: Error {}

  @Test func `an offer from the issuer endpoint is returned without opening the browser`()
    async throws
  {
    let network = FakeNetworkClient(body: #"{"credentials_offer": "offer-from-endpoint"}"#)
    let browser = Browser(returning: redirect)

    let offer = try await PidOfferFetcher(issuerUrl: issuerUrl, networkClient: network)
      .fetchOffer(authenticate: browser.authenticator)

    #expect(offer == "offer-from-endpoint")
    #expect(browser.requests.isEmpty)
    let request = try #require(await network.lastRequest)
    #expect(
      request.url == #URL("https://issuer.example/pid-issuer/issuer/credentialsOffer/create")
    )
    #expect(request.method == .post)
    #expect(request.bodyText == #"{"credentialIds":["eu.europa.ec.eudi.pid_vc_sd_jwt"]}"#)
  }

  @Test func `the browser is opened at the issuer when the endpoint fails`() async throws {
    let network = FakeNetworkClient(error: Unreachable())
    let browser = Browser(returning: redirect)

    let offer = try await PidOfferFetcher(issuerUrl: issuerUrl, networkClient: network)
      .fetchOffer(authenticate: browser.authenticator)

    #expect(offer == redirect.absoluteString)
    #expect(browser.requests.map(\.url) == [issuerUrl])
    #expect(browser.requests.map(\.callbackScheme) == ["openid-credential-offer"])
  }

  @Test func `the browser is opened when the endpoint answers without an offer`() async throws {
    let network = FakeNetworkClient(body: "{}")
    let browser = Browser(returning: redirect)

    let offer = try await PidOfferFetcher(issuerUrl: issuerUrl, networkClient: network)
      .fetchOffer(authenticate: browser.authenticator)

    #expect(offer == redirect.absoluteString)
    #expect(browser.requests.count == 1)
  }

  @Test func `a cancelled browser login gives no offer`() async throws {
    let network = FakeNetworkClient(error: Unreachable())
    let browser = Browser(returning: nil)

    let offer = try await PidOfferFetcher(issuerUrl: issuerUrl, networkClient: network)
      .fetchOffer(authenticate: browser.authenticator)

    #expect(offer == nil)
  }

  @Test func `a redirect without a credential offer throws`() async {
    let network = FakeNetworkClient(error: Unreachable())
    let browser = Browser(returning: #URL("openid-credential-offer://?error=access_denied"))

    await #expect(throws: PidOfferError.missingCredentialOffer) {
      try await PidOfferFetcher(issuerUrl: issuerUrl, networkClient: network)
        .fetchOffer(authenticate: browser.authenticator)
    }
  }
}
