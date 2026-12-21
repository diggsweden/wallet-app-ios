// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

// swift-tools-version: 6.3
import PackageDescription

let package = Package(
  name: "NewPackage",
  platforms: [.macOS(.v13)],
  products: [
    .executable(name: "new-package", targets: ["NewPackage"])
  ],
  dependencies: [
    .package(url: "https://github.com/apple/swift-argument-parser.git", from: "1.8.2")
  ],
  targets: [
    .executableTarget(
      name: "NewPackage",
      dependencies: [
        .product(name: "ArgumentParser", package: "swift-argument-parser")
      ],
      path: "Sources",
    ),
    .testTarget(
      name: "NewPackageTests",
      dependencies: ["NewPackage"],
    ),
  ],
)
