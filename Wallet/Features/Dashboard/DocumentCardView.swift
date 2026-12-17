// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import CredentialInterfaces
import DesignSystem
import SwiftUI

struct DocumentCardView: View {
  let credential: SavedCredential
  @Environment(Router.self) private var router
  @Environment(\.theme) private var theme

  var body: some View {
    Button {
      router.go(to: .credentialDetails(credential))
    } label: {
      HStack(spacing: 10) {
        Image(systemName: "person.text.rectangle")
          .resizable()
          .scaledToFit()
          .frame(width: 29)
          .accessibilityHidden(true)
        Text(credential.displayData?.name ?? "Dokument")
          .textStyle(.h4)
      }
      .foregroundStyle(theme.colors.credential.foreground)
      .padding(WalletTokens.Components.Credential.padding)
      .frame(maxWidth: .infinity, alignment: .leading)
      .background(
        theme.colors.credential.background,
        in: RoundedRectangle(cornerRadius: WalletTokens.Components.Credential.radius),
      )
    }
  }
}

#Preview {
  let credential = SavedCredential(
    issuer: IssuerDisplay(name: "testIssuer", info: nil, imageUrl: nil),
    compactSerialized: "",
    claimDisplayNames: [:],
    claimsCount: 15,
    issuedAt: Date(),
    type: "",
    keyId: "Cred",
    displayData: CredentialDisplayData(name: "Körkort"),
  )

  DocumentCardView(credential: credential)
    .environment(Router())
    .themed
}
