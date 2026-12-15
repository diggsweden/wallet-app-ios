// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation
import OpenAPIRuntime
import OpenAPIURLSession
import WalletGatewayInterface

public struct GatewayApiClient: GatewayApi {
  let client: Client

  public init(
    sessionManager: SessionManager,
    apiKey: String,
    baseUrl: URL,
    deviceInfo: DeviceInfo,
    onServerError: @escaping @Sendable (GatewayFailure) -> Void = { _ in },
  ) {
    client = Client(
      serverURL: baseUrl,
      transport: URLSessionTransport(),
      middlewares: [
        AuthenticationMiddleware(sessionManager: sessionManager, apiKey: apiKey),
        DeviceInfoMiddleware(deviceInfo: deviceInfo),
        TraceContextMiddleware(onServerError: onServerError),
      ],
    )
  }

  public func fetchTrustedListProviders() async throws -> [URL] {
    switch try await client.getLoteProviders() {
      case .ok(let payload):
        guard let providers = try? payload.body.json.items else {
          throw GatewayError.undecodableResponseBody
        }

        return providers.compactMap { provider in
          URL(string: provider.url)
        }

      case .`default`(let status, let response):
        throw GatewayError.problem(ProblemDetails(status: status, response: response))
    }
  }

  public func createAccount(publicKey: PublicKeyComponents) async throws -> String {
    let bodyDto = Components.Schemas.CreateAccountRequest(deviceKey: .init(publicKey))
    let input = Operations.CreateAccount.Input(body: .json(bodyDto))

    switch try await client.createAccount(input) {
      case .created(let payload):
        guard let accountId = try? payload.body.json.accountId else {
          throw GatewayError.undecodableResponseBody
        }
        return accountId

      case .unauthorized:
        throw GatewayError.unauthorized

      case .conflict(let response):
        guard let problemJson = try? response.body.applicationProblemJson else {
          throw GatewayError.invalidResponse
        }

        throw GatewayError.problem(ProblemDetails(from: problemJson))

      case .`default`(let status, let response):
        throw GatewayError.problem(ProblemDetails(status: status, response: response))
    }
  }

  public func getDatabaseGeneration() async throws -> Int {
    switch try await client.getClientConfig() {
      case .ok(let response):
        guard let generation = try? Int(response.body.json.cacheGeneration) else {
          throw GatewayError.undecodableResponseBody
        }
        return generation

      case .notModified:
        throw GatewayError.invalidResponse

      case .default(let statusCode, let response):
        throw GatewayError.problem(ProblemDetails(status: statusCode, response: response))
    }
  }

  public func getKeyAttestation(
    keys: [PublicKeyComponents],
    nonce: String?,
  ) async throws -> String {
    let jwks = keys.map(Components.Schemas.EcJwkRequest.init)
    let bodyDto = Components.Schemas.KeyAttestationRequest(keys: jwks, nonce: nonce)
    let input = Operations.CreateKeyAttestation.Input(body: .json(bodyDto))

    switch try await client.createKeyAttestation(input) {
      case .created(let payload):
        guard let jwt = try? payload.body.json.jwt else {
          throw GatewayError.undecodableResponseBody
        }
        return jwt

      case .unauthorized:
        throw GatewayError.unauthorized

      case .`default`(let statusCode, let response):
        throw GatewayError.problem(ProblemDetails(status: statusCode, response: response))
    }
  }

  public func getWalletInstanceAttestation(key: PublicKeyComponents) async throws -> String {
    let bodyDto = Components.Schemas.WalletInstanceAttestationRequest(key: .init(key))
    let input = Operations.CreateWalletInstanceAttestation.Input(body: .json(bodyDto))

    switch try await client.createWalletInstanceAttestation(input) {
      case .created(let payload):
        guard let jwt = try? payload.body.json.jwt else {
          throw GatewayError.undecodableResponseBody
        }
        return jwt

      case .unauthorized:
        throw GatewayError.unauthorized

      case .`default`(let statusCode, let response):
        throw GatewayError.problem(ProblemDetails(status: statusCode, response: response))
    }
  }
}

private extension Components.Schemas.EcJwkRequest {
  init(_ key: PublicKeyComponents) {
    self.init(kty: key.kty, kid: key.kid, crv: key.crv, x: key.x, y: key.y)
  }
}
