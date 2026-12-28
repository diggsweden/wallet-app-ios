// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

// swift-tools-version: 6.3

import PackageDescription

let package = Package(
  name: "SdJwt",
  platforms: [
    .iOS("17.6")
  ],
  products: [
    .library(
      name: "SdJwt",
      targets: ["SdJwt"],
    )
  ],
  dependencies: [
    .package(
      url: "https://github.com/eu-digital-identity-wallet/eudi-lib-sdjwt-swift.git",
      exact: "0.15.1",
    ),
    .package(url: "https://github.com/SwiftyJSON/SwiftyJSON.git", from: "5.0.2"),
    .package(name: "CredentialInterfaces", path: "../../Interfaces/CredentialInterfaces"),
  ],
  targets: [
    .target(
      name: "SdJwt",
      dependencies: [
        .product(name: "eudi-lib-sdjwt-swift", package: "eudi-lib-sdjwt-swift"),
        .product(name: "SwiftyJSON", package: "SwiftyJSON"),
        .product(name: "CredentialInterfaces", package: "CredentialInterfaces"),
      ],
    ),
    .testTarget(
      name: "SdJwtTests",
      dependencies: [
        "SdJwt",
        .product(name: "CredentialInterfaces", package: "CredentialInterfaces"),
        .product(name: "CredentialInterfacesTestSupport", package: "CredentialInterfaces"),
      ],
    ),
  ],
  swiftLanguageModes: [.v6],
)
