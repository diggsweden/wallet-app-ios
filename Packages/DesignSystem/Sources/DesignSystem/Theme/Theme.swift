// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import SwiftUI
import WalletDesignTokens

public struct Theme: Sendable {
  public typealias Colors = WalletTokens.Colors

  public static let light = Self(colors: .light)
  public static let dark = Self(colors: .dark)

  public let colors: Colors
  public let cornerRadius = WalletTokens.Radius.md
  public let spacing = WalletTokens.Spacing.md
  public let horizontalPadding = WalletTokens.Spacing.xl
}
