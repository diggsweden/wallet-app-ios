// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation

struct LocalDependency {
  let name: String
  let relativePath: String
}

struct PackageTemplate {
  let name: String
  let layout: PackageLayout
  let dependencies: [LocalDependency]

  static let toolsVersion = "6.3"
  static let iOSPlatform = "\"17.6\""
  static let languageMode = ".v6"

  static let currentYear = Calendar.current.component(.year, from: .now)

  static let header = """
    // SPDX-FileCopyrightText: \(currentYear) Digg - Agency for digital government
    //
    // SPDX-License-Identifier: EUPL-1.2
    """

  var files: [(path: String, contents: String)] {
    [
      ("Package.swift", packageManifest),
      (".gitignore", gitignore),
    ] + sources + [
      ("Tests/\(name)Tests/\(name)Tests.swift", tests)
    ]
  }

  private var sources: [(path: String, contents: String)] {
    switch layout {
      case .plain:
        [
          ("Sources/\(name)/\(name).swift", source)
        ]

      case .uiDomain:
        [
          ("Sources/\(name)/UI/\(name)View.swift", view),
          ("Sources/\(name)/Domain/\(name)ViewModel.swift", viewModel),
        ]
    }
  }

  private var packageManifest: String {
    """
    \(Self.header)

    // swift-tools-version: \(Self.toolsVersion)

    import PackageDescription

    let package = Package(
      name: "\(name)",
      platforms: [
        .iOS(\(Self.iOSPlatform))
      ],
      products: [
        .library(
          name: "\(name)",
          targets: ["\(name)"],
        )
      ],
    \(packageDependencies)  targets: [
        .target(
          name: "\(name)"\(targetDependencies)
        ),
        .testTarget(
          name: "\(name)Tests",
          dependencies: ["\(name)"],
        ),
      ],
      swiftLanguageModes: [\(Self.languageMode)],
    )

    """
  }

  private var packageDependencies: String {
    let entries = dependencies.map { dependency in
      ".package(name: \"\(dependency.name)\", path: \"\(dependency.relativePath)\")"
    }
    return dependencyList(entries, indent: "  ").map { "\($0),\n" } ?? ""
  }

  private var targetDependencies: String {
    let entries = dependencies.map { ".product(name: \"\($0.name)\", package: \"\($0.name)\")" }
    return dependencyList(entries, indent: "      ").map { ",\n\($0)," } ?? ""
  }

  private func dependencyList(_ entries: [String], indent: String) -> String? {
    guard !entries.isEmpty else {
      return nil
    }

    let items = entries.map { "\(indent)  \($0)" }.joined(separator: ",\n")
    let trailingComma = entries.count > 1 ? "," : ""
    return "\(indent)dependencies: [\n\(items)\(trailingComma)\n\(indent)]"
  }

  private var gitignore: String {
    """
    .DS_Store
    /.build
    /Packages
    xcuserdata/
    DerivedData/
    .swiftpm/configuration/registries.json
    .swiftpm/xcode/package.xcworkspace/contents.xcworkspacedata
    .netrc

    """
  }

  private var source: String {
    """
    \(Self.header)

    import Foundation

    """
  }

  private var view: String {
    """
    \(Self.header)

    import SwiftUI

    public struct \(name)View: View {
      public init() {}

      public var body: some View {
        EmptyView()
      }
    }

    """
  }

  private var viewModel: String {
    """
    \(Self.header)

    import Observation

    @MainActor
    @Observable
    final class \(name)ViewModel {}

    """
  }

  private var tests: String {
    """
    \(Self.header)

    import Testing

    @testable import \(name)

    struct \(name)Tests {
      @Test func placeholder() {
        #expect(Bool(true))
      }
    }

    """
  }
}
