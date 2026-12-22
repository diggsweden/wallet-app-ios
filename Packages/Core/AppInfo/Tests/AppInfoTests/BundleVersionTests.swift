// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation
import Testing

@testable import AppInfo

struct BundleVersionTests {
  @Test func `display version combines the version and the build number`() throws {
    let bundle = try makeBundle(info: [
      "CFBundleShortVersionString": "1.2.3", "CFBundleVersion": "45",
    ])
    defer { try? FileManager.default.removeItem(at: bundle.bundleURL) }

    #expect(bundle.variantLabel == nil)
    #expect(bundle.displayVersion == "1.2.3 (45)")
  }

  @Test(arguments: ["demo", "local"])
  func `display version ends with the variant when one is set`(variant: String) throws {
    let bundle = try makeBundle(
      info: [
        "CFBundleShortVersionString": "1.2.3",
        "CFBundleVersion": "45",
        "APP_VARIANT": variant,
      ]
    )
    defer { try? FileManager.default.removeItem(at: bundle.bundleURL) }

    #expect(bundle.variantLabel == variant)
    #expect(bundle.displayVersion == "1.2.3 (45) (\(variant))")
  }

  @Test func `an empty variant counts as no variant`() throws {
    let bundle = try makeBundle(
      info: [
        "CFBundleShortVersionString": "1.2.3",
        "CFBundleVersion": "45",
        "APP_VARIANT": "",
      ]
    )
    defer { try? FileManager.default.removeItem(at: bundle.bundleURL) }

    #expect(bundle.variantLabel == nil)
    #expect(bundle.displayVersion == "1.2.3 (45)")
  }

  @Test func `missing version keys give empty strings`() throws {
    let bundle = try makeBundle(info: ["CFBundleName": "Empty"])
    defer { try? FileManager.default.removeItem(at: bundle.bundleURL) }

    #expect(bundle.appVersion.isEmpty)
    #expect(bundle.buildNumber.isEmpty)
  }

  private func makeBundle(info: [String: String]) throws -> Bundle {
    let fileManager = FileManager.default
    let url = fileManager.temporaryDirectory.appending(path: "\(UUID().uuidString).bundle")
    try fileManager.createDirectory(at: url, withIntermediateDirectories: true)
    let plist = try PropertyListSerialization.data(
      fromPropertyList: info,
      format: .xml,
      options: 0,
    )
    try plist.write(to: url.appending(path: "Info.plist"))

    return try #require(Bundle(url: url))
  }
}
