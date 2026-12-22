// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation
import Testing

@testable import NewPackage

struct NewPackageTests {
  @Test func `requires a group`() {
    #expect(throws: (any Error).self) {
      try NewPackage.parse(["Credentials"])
    }
  }

  @Test func `rejects an unknown group`() {
    #expect(throws: (any Error).self) {
      try NewPackage.parse(["Credentials", "--group", "services"])
    }
  }

  @Test(arguments: ["credentials", "My-Package", "1Password", ""])
  func `rejects a name that is not UpperCamelCase`(name: String) {
    #expect(throws: (any Error).self) {
      try NewPackage.parse([name, "--group", "core"])
    }
  }

  @Test(
    arguments: [
      ("features", "plain"),
      ("design", "ui-domain"),
      ("interfaces", "ui-domain"),
    ]
  )
  func `rejects a layout the group does not allow`(group: String, layout: String) {
    #expect(throws: (any Error).self) {
      try NewPackage.parse(["Credentials", "--group", group, "--layout", layout])
    }
  }

  @Test(
    arguments: [
      ("features", "ui-domain"),
      ("core", "plain"),
      ("core", "ui-domain"),
      ("design", "plain"),
      ("interfaces", "plain"),
    ]
  )
  func `accepts a layout the group allows`(group: String, layout: String) throws {
    let command = try NewPackage.parse(["Credentials", "--group", group, "--layout", layout])

    #expect(command.group.rawValue == group)
    #expect(command.layout?.rawValue == layout)
  }

  @Test func `leaves the layout unset when none is given`() throws {
    let command = try NewPackage.parse(["Credentials", "--group", "features"])

    #expect(command.layout == nil)
  }

  @Test func `resolves a dependency in the same group as a sibling path`() throws {
    let packagesURL = try makePackagesDirectory(containing: ["Core/Jose"])
    defer { try? FileManager.default.removeItem(at: packagesURL) }
    let command = try NewPackage.parse(["Credentials", "--group", "core"])

    let dependencies = try command.resolve(["Jose"], in: packagesURL)

    #expect(dependencies.map(\.name) == ["Jose"])
    #expect(dependencies.map(\.relativePath) == ["../Jose"])
  }

  @Test func `resolves a dependency in another group through that group`() throws {
    let packagesURL = try makePackagesDirectory(
      containing: ["Core/Jose", "Interfaces/CredentialInterfaces"]
    )
    defer { try? FileManager.default.removeItem(at: packagesURL) }
    let command = try NewPackage.parse(["Onboarding", "--group", "features"])

    let dependencies = try command.resolve(["Jose", "CredentialInterfaces"], in: packagesURL)

    #expect(
      dependencies.map(\.relativePath) == [
        "../../Core/Jose",
        "../../Interfaces/CredentialInterfaces",
      ]
    )
  }

  @Test func `resolves an ungrouped dependency from the Packages root`() throws {
    let packagesURL = try makePackagesDirectory(containing: ["WalletMacros", "Core/Jose"])
    defer { try? FileManager.default.removeItem(at: packagesURL) }
    let command = try NewPackage.parse(["Credentials", "--group", "core"])

    let dependencies = try command.resolve(["WalletMacros"], in: packagesURL)

    #expect(dependencies.map(\.relativePath) == ["../../WalletMacros"])
  }

  @Test func `rejects a dependency that does not exist`() throws {
    let packagesURL = try makePackagesDirectory(containing: ["Core/Jose"])
    defer { try? FileManager.default.removeItem(at: packagesURL) }
    let command = try NewPackage.parse(["Credentials", "--group", "core"])

    #expect(throws: NewPackageError.self) {
      try command.resolve(["Trust"], in: packagesURL)
    }
  }

  private func makePackagesDirectory(containing packages: [String]) throws -> URL {
    let fileManager = FileManager.default
    let packagesURL = fileManager.temporaryDirectory.appending(path: UUID().uuidString)

    for package in packages {
      let packageURL = packagesURL.appending(path: package)
      try fileManager.createDirectory(at: packageURL, withIntermediateDirectories: true)
      try Data().write(to: packageURL.appending(path: "Package.swift"))
    }

    return packagesURL
  }
}
