// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation

struct ProjectSpec {
  private(set) var contents: String

  func isRegistered(_ name: String) -> Bool {
    contents.contains("\n  \(name):\n    path: Packages/")
  }

  mutating func registerPackage(named name: String, inGroup group: String) throws {
    try append(
      "  \(name):\n    path: Packages/\(group)/\(name)\n    group: Packages/\(group)\n",
      after: #/\npackages:\n(?:\n*  .*\n)+/#,
      section: "packages",
    )
    try append(
      "      - package: \(name)\n        product: \(name)\n",
      after: #/\n  WalletDemo:\n(?:.*\n)*?    dependencies:\n(?: {6}[ -] .*\n)+/#,
      section: "WalletDemo dependencies",
    )
    try append(
      "        - package: \(name)/\(name)Tests\n",
      after: #/\n  PackageTests:\n(?:.*\n)*?      targets:\n(?: {8}- .*\n)+/#,
      section: "PackageTests targets",
    )
  }

  private mutating func append(
    _ text: String,
    after list: Regex<Substring>,
    section: String,
  ) throws {
    guard let match = contents.firstMatch(of: list) else {
      throw NewPackageError.sectionNotFound(section)
    }

    contents.insert(contentsOf: text, at: match.range.upperBound)
  }
}
