// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

// swift-tools-version: 6.3

import PackageDescription

let package = Package(
  name: "Presentation",
  platforms: [
    .iOS("17.6")
  ],
  products: [
    .library(
      name: "Presentation",
      targets: ["Presentation"],
    )
  ],
  dependencies: [
    .package(
      url: "https://github.com/eu-digital-identity-wallet/eudi-lib-ios-openid4vp-swift.git",
      exact: "0.44.1",
    ),
    .package(
      url: "https://github.com/diggsweden/SwiftAccessMechanism.git",
      branch: "chore/spm-vendored-xcframework",
    ),
    .package(name: "CredentialInterfaces", path: "../../Interfaces/CredentialInterfaces"),
    .package(name: "DesignSystem", path: "../../Design/DesignSystem"),
    .package(name: "ErrorReporting", path: "../../Core/ErrorReporting"),
    .package(name: "Jose", path: "../../Core/Jose"),
    .package(name: "OpenId4VCInterface", path: "../../Interfaces/OpenId4VCInterface"),
    .package(name: "SdJwt", path: "../../Core/SdJwt"),
    .package(name: "Trust", path: "../../Core/Trust"),
    .package(name: "UIComponents", path: "../../Design/UIComponents"),
    .package(name: "User", path: "../../Core/User"),
    .package(name: "WalletMacros", path: "../../WalletMacros"),
    .package(name: "WalletNetworking", path: "../../Core/WalletNetworking"),
    .package(name: "WalletSecurity", path: "../../Core/WalletSecurity"),
  ],
  targets: [
    .target(
      name: "Presentation",
      dependencies: [
        .product(name: "OpenID4VP", package: "eudi-lib-ios-openid4vp-swift"),
        .product(name: "CredentialInterfaces", package: "CredentialInterfaces"),
        .product(name: "DesignSystem", package: "DesignSystem"),
        .product(name: "ErrorReporting", package: "ErrorReporting"),
        .product(name: "Jose", package: "Jose"),
        .product(name: "OpenId4VCInterface", package: "OpenId4VCInterface"),
        .product(name: "SdJwt", package: "SdJwt"),
        .product(name: "SwiftAccessMechanism", package: "SwiftAccessMechanism"),
        .product(name: "Trust", package: "Trust"),
        .product(name: "UIComponents", package: "UIComponents"),
        .product(name: "User", package: "User"),
        .product(name: "WalletNetworking", package: "WalletNetworking"),
        .product(name: "WalletSecurity", package: "WalletSecurity"),
      ],
    ),
    .testTarget(
      name: "PresentationTests",
      dependencies: [
        "Presentation",
        .product(name: "OpenID4VP", package: "eudi-lib-ios-openid4vp-swift"),
        .product(name: "CredentialInterfaces", package: "CredentialInterfaces"),
        .product(name: "CredentialInterfacesTestSupport", package: "CredentialInterfaces"),
        .product(name: "Jose", package: "Jose"),
        .product(name: "JoseTestSupport", package: "Jose"),
        .product(name: "OpenId4VCInterface", package: "OpenId4VCInterface"),
        .product(name: "OpenId4VCInterfaceTestSupport", package: "OpenId4VCInterface"),
        .product(name: "WalletMacros", package: "WalletMacros"),
        .product(name: "WalletNetworking", package: "WalletNetworking"),
        .product(name: "WalletNetworkingTestSupport", package: "WalletNetworking"),
      ],
    ),
  ],
  swiftLanguageModes: [.v6],
)
