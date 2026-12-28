// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

// swift-tools-version: 6.3

import PackageDescription

let package = Package(
  name: "ErrorReporting",
  platforms: [
    .iOS("17.6")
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
  ],
  targets: [
    .target(
      name: "ErrorReporting",
      dependencies: [
        .product(name: "AppInfo", package: "AppInfo"),
        .product(name: "ErrorReportingInterface", package: "ErrorReportingInterface"),
      ],
    ),
    .testTarget(
      name: "ErrorReportingTests",
      dependencies: [
        "ErrorReporting",
        .product(name: "AppInfo", package: "AppInfo"),
        .product(name: "ErrorReportingInterface", package: "ErrorReportingInterface"),
      ],
    ),
  ],
  swiftLanguageModes: [.v6],
)
