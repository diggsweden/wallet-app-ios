// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

// swift-tools-version: 6.3

import PackageDescription

let package = Package(
  name: "UIComponents",
  platforms: [
    .iOS("17.6")
  ],
  products: [
    .library(
      name: "UIComponents",
      targets: ["UIComponents"],
    )
  ],
  dependencies: [
    .package(name: "CredentialInterfaces", path: "../../Interfaces/CredentialInterfaces"),
    .package(name: "DesignSystem", path: "../DesignSystem"),
    .package(name: "ErrorReportingInterface", path: "../../Interfaces/ErrorReportingInterface"),
  ],
  targets: [
    .target(
      name: "UIComponents",
      dependencies: [
        .product(name: "CredentialInterfaces", package: "CredentialInterfaces"),
        .product(name: "DesignSystem", package: "DesignSystem"),
        .product(name: "ErrorReportingInterface", package: "ErrorReportingInterface"),
      ],
      resources: [
        .process("Resources")
      ],
    ),
    .testTarget(
      name: "UIComponentsTests",
      dependencies: ["UIComponents"],
    ),
  ],
  swiftLanguageModes: [.v6],
)
