// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation
import Jose
import WalletGatewayInterface

public struct WalletSessionSigner: SessionSigningProvider {
  public init() {}

  public func keyId() throws -> String {
    let key = try SigningKeyStore.getOrCreateKey(withTag: .deviceKey)
    guard let keyId = try? WalletJoseJWK(key.publicKey).thumbprint() else {
      throw SessionError.noKeyId
    }
    return keyId
  }

  public func signSessionJwt(keyId: String, nonce: String) async throws -> String {
    struct SessionPayload: Codable {
      let nonce: String
    }
    let key = try SigningKeyStore.getOrCreateKey(withTag: .deviceKey)
    let header = WalletJWSDefaultHeader(algorithm: .ES256, keyID: keyId)
    let payload = SessionPayload(nonce: nonce)
    return try await JwtUtil.signJwt(with: key, payload: payload, header: header)
  }
}
