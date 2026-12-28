// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

// swift-tools-version: 6.3

import PackageDescription

let package = Package(
  name: "ErrorReportingInterface",
  platforms: [
    .iOS("17.6")
  ],
  products: [
    .library(
      name: "ErrorReportingInterface",
      targets: ["ErrorReportingInterface"],
    )
  ],
  targets: [
    .target(
      name: "ErrorReportingInterface"
    )
  ],
  swiftLanguageModes: [.v6],
)
