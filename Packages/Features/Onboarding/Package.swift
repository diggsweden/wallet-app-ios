// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

// swift-tools-version: 6.3

import PackageDescription

let package = Package(
  name: "Onboarding",
  platforms: [
    .iOS(.v17)
  ],
  products: [
    .library(
      name: "Onboarding",
      targets: ["Onboarding"],
    )
  ],
  dependencies: [
    .package(url: "https://github.com/SDWebImage/SDWebImageSwiftUI.git", exact: "3.1.4"),
    .package(
      url: "https://github.com/diggsweden/SwiftAccessMechanism.git",
      branch: "chore/spm-vendored-xcframework",
    ),
    .package(name: "AppInfo", path: "../../Core/AppInfo"),
    .package(name: "DesignSystem", path: "../../Design/DesignSystem"),
    .package(name: "ErrorReporting", path: "../../Core/ErrorReporting"),
    .package(name: "UIComponents", path: "../../Design/UIComponents"),
    .package(name: "WalletGatewayInterface", path: "../../Interfaces/WalletGatewayInterface"),
    .package(name: "WalletMacros", path: "../../WalletMacros"),
    .package(name: "WalletSecurity", path: "../../Core/WalletSecurity"),
  ],
  targets: [
    .target(
      name: "Onboarding",
      dependencies: [
        .product(name: "AppInfo", package: "AppInfo"),
        .product(name: "DesignSystem", package: "DesignSystem"),
        .product(name: "ErrorReporting", package: "ErrorReporting"),
        .product(name: "SDWebImageSwiftUI", package: "SDWebImageSwiftUI"),
        .product(name: "SwiftAccessMechanism", package: "SwiftAccessMechanism"),
        .product(name: "UIComponents", package: "UIComponents"),
        .product(name: "WalletGatewayInterface", package: "WalletGatewayInterface"),
        .product(name: "WalletMacros", package: "WalletMacros"),
        .product(name: "WalletSecurity", package: "WalletSecurity"),
      ],
      resources: [
        .process("Resources")
      ],
    ),
    .testTarget(
      name: "OnboardingTests",
      dependencies: [
        "Onboarding",
        .product(name: "ErrorReporting", package: "ErrorReporting"),
        .product(name: "SwiftAccessMechanism", package: "SwiftAccessMechanism"),
      ],
    ),
  ],
  swiftLanguageModes: [.v6],
)
