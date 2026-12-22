// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import ArgumentParser

enum PackageLayout: String, CaseIterable, ExpressibleByArgument {
  case plain
  case uiDomain = "ui-domain"
}

enum PackageGroup: String, CaseIterable, ExpressibleByArgument {
  case features
  case core
  case design
  case interfaces

  var directory: String {
    rawValue.capitalized
  }

  var allowedLayouts: [PackageLayout] {
    switch self {
      case .features: [.uiDomain]
      case .core: [.plain, .uiDomain]
      case .design, .interfaces: [.plain]
    }
  }

  var defaultLayout: PackageLayout {
    self == .features ? .uiDomain : .plain
  }
}
