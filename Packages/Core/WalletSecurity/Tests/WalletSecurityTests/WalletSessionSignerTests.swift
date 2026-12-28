// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import CryptoKit
import JoseTestSupport
import Testing

@testable import WalletSecurity

@Suite("WalletSessionSigner")
struct WalletSessionSignerTests {
  @Test("The session JWT is typed and bound to the account and gateway")
  func signSessionJwt() async throws {
    let key = try SecureEnclave.P256.Signing.PrivateKey()
    let signer = WalletSessionSigner { key }
    let keyId = try signer.keyId()

    let jwt = try await signer.signSessionJwt(
      keyId: keyId,
      nonce: "nonce",
      accountId: "account-id",
      audience: "https://gateway.example",
    )

    let decoded = try DecodedJwt(compact: jwt)
    #expect(decoded.headerString("typ") == "wallet-auth-challenge+jwt")
    #expect(decoded.headerString("alg") == "ES256")
    #expect(decoded.headerString("kid") == keyId)
    #expect(decoded.claim("nonce") == "nonce")
    #expect(decoded.claim("sub") == "account-id")
    #expect(decoded.claim("aud") == "https://gateway.example")
    #expect(try decoded.verifies(with: key.publicKey))
  }
}
