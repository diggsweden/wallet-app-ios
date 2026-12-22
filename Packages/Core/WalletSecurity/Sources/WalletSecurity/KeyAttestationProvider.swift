// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Jose
import OpenId4VCInterface
import WalletGatewayInterface

public struct KeyAttestationProvider: KeyAttestationProviding {
  let gatewayApiClient: any GatewayApi

  public init(gatewayApiClient: any GatewayApi) {
    self.gatewayApiClient = gatewayApiClient
  }

  public func keyAttestation(for keys: [WalletJoseJWK], nonce: String?) async throws -> String {
    let keyComponents = try keys.map { try $0.toPublicKeyComponents() }
    return try await gatewayApiClient.getKeyAttestation(keys: keyComponents, nonce: nonce)
  }
}
