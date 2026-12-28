// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

// swift-tools-version: 6.3

import PackageDescription

let package = Package(
  name: "Issuance",
  platforms: [
    .iOS("17.6")
  ],
  products: [
    .library(
      name: "Issuance",
      targets: ["Issuance"],
    )
  ],
  dependencies: [
    .package(
      url: "https://github.com/eu-digital-identity-wallet/eudi-lib-ios-openid4vci-swift.git",
      exact: "0.55.6",
    ),
    .package(url: "https://github.com/airsidemobile/JOSESwift.git", exact: "3.0.0"),
    .package(name: "CredentialInterfaces", path: "../../Interfaces/CredentialInterfaces"),
    .package(name: "Jose", path: "../../Core/Jose"),
    .package(name: "OpenId4VCInterface", path: "../../Interfaces/OpenId4VCInterface"),
    .package(name: "SdJwt", path: "../../Core/SdJwt"),
    .package(name: "Trust", path: "../../Core/Trust"),
    .package(name: "WalletMacros", path: "../../WalletMacros"),
    .package(name: "WalletNetworking", path: "../../Core/WalletNetworking"),
  ],
  targets: [
    .target(
      name: "Issuance",
      dependencies: [
        .product(name: "OpenID4VCI", package: "eudi-lib-ios-openid4vci-swift"),
        .product(name: "CredentialInterfaces", package: "CredentialInterfaces"),
        .product(name: "JOSESwift", package: "JOSESwift"),
        .product(name: "Jose", package: "Jose"),
        .product(name: "OpenId4VCInterface", package: "OpenId4VCInterface"),
        .product(name: "SdJwt", package: "SdJwt"),
        .product(name: "Trust", package: "Trust"),
        .product(name: "WalletNetworking", package: "WalletNetworking"),
      ],
    ),
    .testTarget(
      name: "IssuanceTests",
      dependencies: [
        "Issuance",
        .product(name: "OpenID4VCI", package: "eudi-lib-ios-openid4vci-swift"),
        .product(name: "CredentialInterfacesTestSupport", package: "CredentialInterfaces"),
        .product(name: "Jose", package: "Jose"),
        .product(name: "JoseTestSupport", package: "Jose"),
        .product(name: "OpenId4VCInterface", package: "OpenId4VCInterface"),
        .product(name: "OpenId4VCInterfaceTestSupport", package: "OpenId4VCInterface"),
        .product(name: "Trust", package: "Trust"),
        .product(name: "WalletMacros", package: "WalletMacros"),
        .product(name: "WalletNetworking", package: "WalletNetworking"),
        .product(name: "WalletNetworkingTestSupport", package: "WalletNetworking"),
      ],
    ),
  ],
  swiftLanguageModes: [.v6],
)
