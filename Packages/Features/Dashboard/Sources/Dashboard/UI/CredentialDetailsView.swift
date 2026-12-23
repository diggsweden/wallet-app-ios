// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import CredentialInterfaces
import DesignSystem
import SdJwt
import SwiftUI
import UIComponents

public struct CredentialDetailsView: View {
  @Environment(\.theme) private var theme

  private let credential: SavedCredential

  public init(credential: SavedCredential) {
    self.credential = credential
  }

  public var body: some View {
    SoftEdgeScrollView {
      VStack(spacing: 30) {
        IssuerDisplayView(issuerDisplayData: credential.issuer)
        if let claims = try? credential.getClaimUiModels() {
          CredentialView(claims: claims)
        }
      }
      .padding(.horizontal, theme.horizontalPadding)
    }
    .navigationTitle("Attributsintyg")
    .navigationBarTitleDisplayMode(.inline)
  }
}
