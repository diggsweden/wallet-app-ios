// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import SwiftUI

struct ThemeModifier: ViewModifier {
  @Environment(\.colorScheme) private var scheme
  let defaultTextStyle: TextStyle = .body

  func body(content: Content) -> some View {
    let theme = (scheme == .dark) ? Theme.dark : Theme.light
    return
      content
      .environment(\.theme, theme)
      .textStyle(defaultTextStyle)
      .tint(theme.colors.actionPrimary)
      .background(theme.colors.backgroundPage)
      .foregroundStyle(theme.colors.textPrimary)
  }
}

extension View {
  public var themed: some View { modifier(ThemeModifier()) }
}
