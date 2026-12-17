// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import DesignSystem
import SwiftUI

public struct WalletTitleView: View {
  @Environment(\.theme) private var theme

  public init() {}

  public var body: some View {
    VStack(spacing: WalletTokens.Spacing.md) {
      Text("Plånboken")
        .textStyle(.h1)
      Text("Hela Sveriges digitala identitetsplånbok")
        .textStyle(.bodyLarge)
        .multilineTextAlignment(.center)
    }
    .foregroundStyle(theme.colors.textPrimary)
  }
}

#Preview {
  WalletTitleView()
}
