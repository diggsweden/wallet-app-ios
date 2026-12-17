// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import CredentialInterfaces
import DesignSystem
import SwiftUI

struct PidCardView: View {
  let credential: SavedCredential
  @Environment(Router.self) private var router
  @Environment(\.theme) private var theme

  var body: some View {
    Button {
      router.go(to: .credentialDetails(credential))
    } label: {
      HStack(alignment: .center, spacing: 24) {
        Image(systemName: "person.text.rectangle")
          .resizable()
          .scaledToFit()
          .frame(width: 29)
          .padding(14)
          .background(theme.colors.credential.badge, in: .circle)
          .foregroundStyle(theme.colors.credential.badgeIcon)
          .accessibilityHidden(true)

        VStack(alignment: .leading, spacing: 14) {
          Text("Min ID-handling").textStyle(.h3)
          Text("Uppdaterad: \(credential.issuedAt, format: .dateTime.day().month().year())")
            .textStyle(.body)
        }
      }
      .frame(maxWidth: .infinity)
      .foregroundStyle(theme.colors.credential.foreground)
      .padding(WalletTokens.Components.Credential.padding)
      .contentShape(Rectangle())
    }
    .background(
      RoundedRectangle(cornerRadius: WalletTokens.Components.Credential.radius, style: .continuous)
        .fill(theme.colors.credential.background)
    )
    .buttonStyle(.plain)
    .containerShape(Rectangle())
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
    keyId: "",
    displayData: nil,
  )

  VStack {
    PidCardView(credential: credential)
  }
  .environment(Router())
}
