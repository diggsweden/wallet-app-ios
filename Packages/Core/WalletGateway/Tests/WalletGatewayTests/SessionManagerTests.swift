// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation
import HTTPTypes
import OpenAPIRuntime
import Testing
import WalletGatewayInterface

@testable import WalletGateway

@Suite("SessionManager")
struct SessionManagerTests {
  @Test("The challenge is signed for the requesting account and the gateway base URL")
  func signsForAccountAndGateway() async throws {
    let signer = RecordingSessionSigner()
    let manager = SessionManager(
      signingProvider: signer,
      accountIdProvider: StubAccountIdProvider(),
      baseUrl: try #require(URL(string: "https://gateway.example/base")),
      deviceInfo: DeviceInfo(os: "iOS", osVersion: "26.0", model: "iPhone", appVersion: "1.0"),
      transport: SessionTransport(),
    )

    #expect(try await manager.getToken() == "session-id")
    #expect(
      await signer.requests == [
        .init(
          keyId: "key-id",
          nonce: "nonce",
          accountId: "account-id",
          audience: "https://gateway.example/base",
        )
      ]
    )
  }
}

private struct StubAccountIdProvider: AccountIdProvider {
  func accountId() -> String? { "account-id" }
}

private actor RecordingSessionSigner: SessionSigningProvider {
  struct Request: Equatable {
    let keyId: String
    let nonce: String
    let accountId: String
    let audience: String
  }

  private(set) var requests: [Request] = []

  nonisolated func keyId() -> String { "key-id" }

  func signSessionJwt(
    keyId: String,
    nonce: String,
    accountId: String,
    audience: String,
  ) -> String {
    requests.append(
      Request(keyId: keyId, nonce: nonce, accountId: accountId, audience: audience)
    )
    return "signed-jwt"
  }
}

private struct SessionTransport: ClientTransport {
  func send(
    _ request: HTTPRequest,
    body: HTTPBody?,
    baseURL: URL,
    operationID: String,
  ) -> (HTTPResponse, HTTPBody?) {
    let json =
      operationID == Operations.InitChallenge.id
      ? #"{"nonce":"nonce"}"# : #"{"sessionId":"session-id"}"#
    let response = HTTPResponse(status: .ok, headerFields: [.contentType: "application/json"])
    return (response, HTTPBody(json))
  }
}
