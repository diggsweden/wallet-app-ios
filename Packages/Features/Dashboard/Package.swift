// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

// swift-tools-version: 6.3

import PackageDescription

let package = Package(
  name: "Dashboard",
  platforms: [
    .iOS("17.6")
  ],
  products: [
    .library(
      name: "Dashboard",
      targets: ["Dashboard"],
    )
  ],
  dependencies: [
    .package(name: "CredentialInterfaces", path: "../../Interfaces/CredentialInterfaces"),
    .package(name: "DesignSystem", path: "../../Design/DesignSystem"),
    .package(name: "SdJwt", path: "../../Core/SdJwt"),
    .package(name: "UIComponents", path: "../../Design/UIComponents"),
  ],
  targets: [
    .target(
      name: "Dashboard",
      dependencies: [
        .product(name: "CredentialInterfaces", package: "CredentialInterfaces"),
        .product(name: "DesignSystem", package: "DesignSystem"),
        .product(name: "SdJwt", package: "SdJwt"),
        .product(name: "UIComponents", package: "UIComponents"),
      ],
    )
  ],
  swiftLanguageModes: [.v6],
)
