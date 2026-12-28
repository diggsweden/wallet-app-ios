// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation
import OpenAPIRuntime
import OpenAPIURLSession
import WalletGatewayInterface

public final actor SessionManager {
  private var token: String?
  private let signingProvider: any SessionSigningProvider
  private let accountIdProvider: any AccountIdProvider
  private let audience: String
  let client: Client

  public init(
    signingProvider: any SessionSigningProvider,
    accountIdProvider: any AccountIdProvider,
    baseUrl: URL,
    deviceInfo: DeviceInfo,
    transport: any ClientTransport = URLSessionTransport(),
  ) {
    self.signingProvider = signingProvider
    self.accountIdProvider = accountIdProvider
    audience = baseUrl.absoluteString
    client = Client(
      serverURL: baseUrl,
      transport: transport,
      middlewares: [DeviceInfoMiddleware(deviceInfo: deviceInfo)],
    )
  }

  public func getToken() async throws -> String {
    guard let accountId = await accountIdProvider.accountId() else {
      reset()
      throw SessionError.noAccountId
    }

    if let token {
      return token
    }

    return try await initSession(accountId: accountId)
  }

  public func reset() {
    token = nil
  }

  private func initSession(accountId: String) async throws -> String {
    let keyId = try signingProvider.keyId()
    let nonce = try await getChallenge(accountId: accountId, keyId: keyId)
    let sessionToken = try await validateChallenge(
      accountId: accountId,
      keyId: keyId,
      nonce: nonce,
    )
    self.token = sessionToken
    return sessionToken
  }

  private func getChallenge(accountId: String, keyId: String) async throws -> String {
    let query = Operations.InitChallenge.Input.Query(accountId: accountId, keyId: keyId)

    switch try await client.initChallenge(query: query) {
      case .ok(let payload):
        guard let nonce = try? payload.body.json.nonce else {
          throw SessionError.undecodableResponseBody
        }
        return nonce

      case .unauthorized:
        throw SessionError.unauthorized

      case .`default`(let status, let response):
        throw SessionError.problem(ProblemDetails(status: status, response: response))
    }
  }

  private func validateChallenge(
    accountId: String,
    keyId: String,
    nonce: String,
  ) async throws -> String {
    let jwt = try await signingProvider.signSessionJwt(
      keyId: keyId,
      nonce: nonce,
      accountId: accountId,
      audience: audience,
    )
    let input = Operations.ValidateChallenge.Input(body: .json(.init(signedJwt: jwt)))

    switch try await client.validateChallenge(input) {
      case .ok(let payload):
        guard let sessionId = try? payload.body.json.sessionId else {
          throw SessionError.undecodableResponseBody
        }
        return sessionId

      case .unauthorized:
        throw SessionError.unauthorized

      case .`default`(let status, let response):
        throw SessionError.problem(ProblemDetails(status: status, response: response))
    }
  }
}
