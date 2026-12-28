// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import CryptoKit
import Foundation
import Jose
import WalletGatewayInterface

public struct WalletSessionSigner: SessionSigningProvider {
  private let deviceKey: @Sendable () throws -> SecureEnclave.P256.Signing.PrivateKey

  public init() {
    self.init { try SigningKeyStore.getOrCreateKey(withTag: .deviceKey) }
  }

  init(deviceKey: @escaping @Sendable () throws -> SecureEnclave.P256.Signing.PrivateKey) {
    self.deviceKey = deviceKey
  }

  public func keyId() throws -> String {
    let key = try deviceKey()
    guard let keyId = try? WalletJoseJWK(key.publicKey).thumbprint() else {
      throw SessionError.noKeyId
    }
    return keyId
  }

  public func signSessionJwt(
    keyId: String,
    nonce: String,
    accountId: String,
    audience: String,
  ) async throws -> String {
    struct SessionPayload: Codable {
      let nonce: String
      let sub: String
      let aud: String
    }
    let key = try deviceKey()
    let header = WalletJWSDefaultHeader(
      algorithm: .ES256,
      keyID: keyId,
      type: "wallet-auth-challenge+jwt",
    )
    let payload = SessionPayload(nonce: nonce, sub: accountId, aud: audience)
    return try await JwtUtil.signJwt(with: key, payload: payload, header: header)
  }
}
