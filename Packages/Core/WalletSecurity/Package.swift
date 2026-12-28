// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

// swift-tools-version: 6.3

import PackageDescription

let package = Package(
  name: "WalletSecurity",
  platforms: [
    .iOS(.v17)
  ],
  products: [
    .library(
      name: "WalletSecurity",
      targets: ["WalletSecurity"],
    )
  ],
  dependencies: [
    .package(
      url: "https://github.com/diggsweden/SwiftAccessMechanism.git",
      branch: "chore/spm-vendored-xcframework",
    ),
    .package(name: "Jose", path: "../Jose"),
    .package(name: "User", path: "../User"),
    .package(name: "OpenId4VCInterface", path: "../../Interfaces/OpenId4VCInterface"),
    .package(name: "WalletGatewayInterface", path: "../../Interfaces/WalletGatewayInterface"),
  ],
  targets: [
    .target(
      name: "WalletSecurity",
      dependencies: [
        .product(name: "Jose", package: "Jose"),
        .product(name: "User", package: "User"),
        .product(name: "OpenId4VCInterface", package: "OpenId4VCInterface"),
        .product(name: "SwiftAccessMechanism", package: "SwiftAccessMechanism"),
        .product(name: "WalletGatewayInterface", package: "WalletGatewayInterface"),
      ],
    ),
    .testTarget(
      name: "WalletSecurityTests",
      dependencies: [
        "WalletSecurity",
        .product(name: "JoseTestSupport", package: "Jose"),
      ],
    ),
  ],
  swiftLanguageModes: [.v6],
)
