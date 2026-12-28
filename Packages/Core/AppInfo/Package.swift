// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

// swift-tools-version: 6.3

import PackageDescription

let package = Package(
  name: "AppInfo",
  platforms: [
    .iOS("17.6")
  ],
  products: [
    .library(
      name: "AppInfo",
      targets: ["AppInfo"],
    )
  ],
  targets: [
    .target(
      name: "AppInfo"
    ),
    .testTarget(
      name: "AppInfoTests",
      dependencies: ["AppInfo"],
    ),
  ],
  swiftLanguageModes: [.v6],
)
