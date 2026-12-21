// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

// swift-tools-version: 6.3

import PackageDescription

let package = Package(
  name: "ErrorReporting",
  platforms: [
    .iOS(.v17)
  ],
  products: [
    .library(
      name: "ErrorReporting",
      targets: ["ErrorReporting"],
    )
  ],
  dependencies: [
    .package(name: "AppInfo", path: "../AppInfo"),
    .package(
      name: "ErrorReportingInterface",
      path: "../../Interfaces/ErrorReportingInterface",
    ),
    .package(name: "OpenId4VCInterface", path: "../../Interfaces/OpenId4VCInterface"),
    .package(name: "WalletGatewayInterface", path: "../../Interfaces/WalletGatewayInterface"),
    .package(name: "WalletMacros", path: "../../WalletMacros"),
    .package(name: "WalletNetworking", path: "../WalletNetworking"),
  ],
  targets: [
    .target(
      name: "ErrorReporting",
      dependencies: [
        .product(name: "AppInfo", package: "AppInfo"),
        .product(name: "ErrorReportingInterface", package: "ErrorReportingInterface"),
        .product(name: "WalletGatewayInterface", package: "WalletGatewayInterface"),
        .product(name: "WalletNetworking", package: "WalletNetworking"),
      ],
    ),
    .testTarget(
      name: "ErrorReportingTests",
      dependencies: [
        "ErrorReporting",
        .product(name: "AppInfo", package: "AppInfo"),
        .product(name: "ErrorReportingInterface", package: "ErrorReportingInterface"),
        .product(name: "OpenId4VCInterface", package: "OpenId4VCInterface"),
        .product(name: "WalletGatewayInterface", package: "WalletGatewayInterface"),
        .product(name: "WalletMacros", package: "WalletMacros"),
        .product(name: "WalletNetworking", package: "WalletNetworking"),
      ],
    ),
  ],
  swiftLanguageModes: [.v6],
)
