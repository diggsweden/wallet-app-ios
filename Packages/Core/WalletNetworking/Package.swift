// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

// swift-tools-version: 6.3

import PackageDescription

let package = Package(
  name: "WalletNetworking",
  platforms: [
    .iOS("17.6")
  ],
  products: [
    .library(
      name: "WalletNetworking",
      targets: ["WalletNetworking"],
    ),
    .library(
      name: "WalletNetworkingTestSupport",
      targets: ["WalletNetworkingTestSupport"],
    ),
  ],
  dependencies: [
    .package(
      name: "ErrorReportingInterface",
      path: "../../Interfaces/ErrorReportingInterface",
    ),
    .package(name: "WalletMacros", path: "../../WalletMacros"),
  ],
  targets: [
    .target(
      name: "WalletNetworking",
      dependencies: [
        .product(name: "ErrorReportingInterface", package: "ErrorReportingInterface")
      ],
    ),
    .target(
      name: "WalletNetworkingTestSupport",
      dependencies: ["WalletNetworking"],
    ),
    .testTarget(
      name: "WalletNetworkingTests",
      dependencies: [
        "WalletNetworking",
        "WalletNetworkingTestSupport",
        .product(name: "WalletMacros", package: "WalletMacros"),
      ],
    ),
  ],
  swiftLanguageModes: [.v6],
)
