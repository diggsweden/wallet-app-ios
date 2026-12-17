// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import SwiftUI
import WalletDesignTokens

struct TextMetrics {
  let font: Font
  let lineHeightFactor: CGFloat?
}

public enum TextStyle: Sendable {
  case h1,
    h2,
    h3,
    h4,
    h5,
    h6,
    body,
    bodyLarge,
    bodySmall,
    caption,
    caption2,
    label,
    labelLarge,
    bodyMedium

  var metrics: TextMetrics {
    let (typography, relativeTo): (WalletTokens.Typography, Font.TextStyle) =
      switch self {
        case .h1: (.display, .largeTitle)
        case .h2: (.heading, .title)
        case .h3, .h4: (.subtitle, .title3)
        case .h5: (.body, .headline)
        case .h6, .label: (.small, .footnote)
        case .body, .bodyLarge, .bodyMedium: (.body, .body)
        case .bodySmall: (.small, .body)
        case .caption: (.caption, .caption)
        case .caption2: (.caption, .caption2)
        case .labelLarge: (.body, .subheadline)
      }

    let weight: Font.Weight =
      switch self {
        case .h5, .h6, .label, .labelLarge, .bodyMedium: .semibold
        default: typography.fontWeight
      }

    return TextMetrics(
      font: .custom(typography.family, size: typography.size, relativeTo: relativeTo)
        .weight(weight),
      lineHeightFactor: typography.lineHeightFactor,
    )
  }
}

private extension WalletTokens.Typography {
  var fontWeight: Font.Weight {
    switch weight {
      case 700: .bold
      case 600: .semibold
      default: .regular
    }
  }
}
