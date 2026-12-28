// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

// swift-tools-version: 6.3

import PackageDescription

let package = Package(
  name: "Settings",
  platforms: [
    .iOS("17.6")
  ],
  products: [
    .library(
      name: "Settings",
      targets: ["Settings"],
    )
  ],
  dependencies: [
    .package(name: "AppInfo", path: "../../Core/AppInfo"),
    .package(name: "DesignSystem", path: "../../Design/DesignSystem"),
    .package(name: "WalletMacros", path: "../../WalletMacros"),
  ],
  targets: [
    .target(
      name: "Settings",
      dependencies: [
        .product(name: "AppInfo", package: "AppInfo"),
        .product(name: "DesignSystem", package: "DesignSystem"),
        .product(name: "WalletMacros", package: "WalletMacros"),
      ],
    )
  ],
  swiftLanguageModes: [.v6],
)
