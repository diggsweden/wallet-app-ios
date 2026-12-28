// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

// swift-tools-version: 6.3

import PackageDescription

let package = Package(
  name: "QRScanner",
  platforms: [
    .iOS("17.6")
  ],
  products: [
    .library(
      name: "QRScanner",
      targets: ["QRScanner"],
    )
  ],
  dependencies: [
    .package(name: "DesignSystem", path: "../../Design/DesignSystem"),
    .package(name: "UIComponents", path: "../../Design/UIComponents"),
  ],
  targets: [
    .target(
      name: "QRScanner",
      dependencies: [
        .product(name: "DesignSystem", package: "DesignSystem"),
        .product(name: "UIComponents", package: "UIComponents"),
      ],
      resources: [
        .process("Resources")
      ],
    ),
    .testTarget(
      name: "QRScannerTests",
      dependencies: ["QRScanner"],
    ),
  ],
  swiftLanguageModes: [.v6],
)
