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
    .package(
      url: "git@github.com:diggsweden/wallet-design-tokens.git",
      exact: "0.0.1",
    )
  ],
  targets: [
    .target(
      name: "DesignSystem",
      dependencies: [
        .product(name: "WalletDesignTokens", package: "wallet-design-tokens")
      ],
      resources: [
        .process("Resources/Fonts")
      ],
    )
  ],
  swiftLanguageModes: [.v6],
)
