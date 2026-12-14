// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

// swift-tools-version: 6.3

import PackageDescription

let package = Package(
  name: "DesignSystem",
  platforms: [
    .iOS(.v17)
  ],
  products: [
    .library(
      name: "DesignSystem",
      targets: ["DesignSystem"],
    )
  ],
  dependencies: [
    .package(name: "WalletDesignTokens", path: "../../../wallet-design-system")
  ],
  targets: [
    .target(
      name: "DesignSystem",
      dependencies: [
        .product(name: "WalletDesignTokens", package: "WalletDesignTokens")
      ],
      resources: [
        .process("Resources/Fonts")
      ],
    )
  ],
  swiftLanguageModes: [.v6],
)
