// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

// swift-tools-version: 6.3
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
  name: "WalletGatewayInterface",
  platforms: [
    .iOS("17.6")
  ],
  products: [
    .library(
      name: "WalletGatewayInterface",
      targets: ["WalletGatewayInterface"],
    )
  ],
  dependencies: [
    .package(name: "ErrorReportingInterface", path: "../ErrorReportingInterface")
  ],
  targets: [
    .target(
      name: "WalletGatewayInterface",
      dependencies: [
        .product(name: "ErrorReportingInterface", package: "ErrorReportingInterface")
      ],
    )
  ],
  swiftLanguageModes: [.v6],
)
