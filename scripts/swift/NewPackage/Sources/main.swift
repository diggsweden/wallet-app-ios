// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import ArgumentParser
import Foundation

struct NewPackage: ParsableCommand {
  static let configuration = CommandConfiguration(
    commandName: "new-package",
    abstract: "Scaffold a local Swift package under Packages/ and wire it into project.yml.",
    discussion: """
      Creates Packages/<Group>/<Name> with a library target and a test target, registers it in \
      project.yml (packages, WalletDemo dependencies, PackageTests scheme) and regenerates \
      the Xcode project.

      Layouts: 'plain' creates Sources/<Name>/<Name>.swift. 'ui-domain' creates \
      Sources/<Name>/UI and Sources/<Name>/Domain with placeholder files. Features always \
      use ui-domain, core may use either, design and interfaces are always plain.
      """,
  )

  @Argument(help: "The package name, in UpperCamelCase (e.g. Credentials).")
  var name: String

  @Option(help: "The group folder under Packages/ the package belongs to.")
  var group: PackageGroup

  @Option(help: "The source layout. Defaults to ui-domain for features, plain otherwise.")
  var layout: PackageLayout?

  @Option(
    name: [.short, .customLong("depends-on")],
    parsing: .upToNextOption,
    help: "Local packages from project.yml the new package depends on.",
  )
  var dependencies: [String] = []

  func validate() throws {
    guard name.wholeMatch(of: /[A-Z][A-Za-z0-9]*/) != nil else {
      throw ValidationError("Package name must be UpperCamelCase alphanumeric, got '\(name)'.")
    }

    if let layout, !group.allowedLayouts.contains(layout) {
      let allowed = group.allowedLayouts.map(\.rawValue).joined(separator: ", ")
      throw ValidationError(
        """
        The \(group.rawValue) group does not support the \(layout.rawValue) layout. \
        Allowed: \(allowed).
        """
      )
    }
  }

  func run() throws {
    let fileManager = FileManager.default
    let repoRoot = try findRepoRoot()
    let specURL = repoRoot.appending(path: "project.yml")
    let packagePath = "Packages/\(group.directory)/\(name)"
    let packageURL = repoRoot.appending(path: packagePath)

    guard !fileManager.fileExists(atPath: packageURL.path) else {
      throw NewPackageError.packageDirectoryExists(path: packagePath)
    }

    var spec = ProjectSpec(contents: try String(contentsOf: specURL, encoding: .utf8))

    guard !spec.isRegistered(name) else {
      throw NewPackageError.packageAlreadyRegistered(name: name)
    }

    let template = PackageTemplate(
      name: name,
      layout: layout ?? group.defaultLayout,
      dependencies: try resolve(dependencies, in: repoRoot.appending(path: "Packages")),
    )
    try spec.registerPackage(named: name, inGroup: group.directory)

    let files = template.files

    do {
      for file in files {
        let url = packageURL.appending(path: file.path)
        try fileManager.createDirectory(
          at: url.deletingLastPathComponent(),
          withIntermediateDirectories: true,
        )
        try file.contents.write(to: url, atomically: true, encoding: .utf8)
      }
      try spec.contents.write(to: specURL, atomically: true, encoding: .utf8)
    } catch {
      try? fileManager.removeItem(at: packageURL)
      throw error
    }

    print("✓ Created \(packagePath)")
    for file in files {
      print("    \(packagePath)/\(file.path)")
    }
    print("✓ Registered \(name) in project.yml (packages, WalletDemo, PackageTests)")

    print("\nRunning just generate...")
    fflush(stdout)
    try generateProject(in: repoRoot)
    print("✓ Regenerated Wallet.xcodeproj")
  }

  func resolve(_ names: [String], in packagesURL: URL) throws -> [LocalDependency] {
    let fileManager = FileManager.default
    let groups = try fileManager.contentsOfDirectory(atPath: packagesURL.path)

    return try names.map { dependency in
      let paths = [dependency] + groups.map { "\($0)/\(dependency)" }
      let manifestExists = { (path: String) in
        fileManager.fileExists(atPath: packagesURL.appending(path: "\(path)/Package.swift").path)
      }

      guard let path = paths.first(where: manifestExists) else {
        throw NewPackageError.unknownDependency(name: dependency)
      }

      let isInSameGroup = path == "\(group.directory)/\(dependency)"
      return LocalDependency(
        name: dependency,
        relativePath: isInSameGroup ? "../\(dependency)" : "../../\(path)",
      )
    }
  }

  private func findRepoRoot() throws -> URL {
    var current = URL(filePath: FileManager.default.currentDirectoryPath)

    while current.path != "/" {
      if FileManager.default.fileExists(atPath: current.appending(path: "project.yml").path) {
        return current
      }
      current.deleteLastPathComponent()
    }

    throw NewPackageError.repoRootNotFound
  }

  private func generateProject(in directory: URL) throws {
    let process = Process()
    process.executableURL = URL(filePath: "/usr/bin/env")
    process.arguments = ["just", "generate"]
    process.currentDirectoryURL = directory
    try process.run()
    process.waitUntilExit()

    guard process.terminationStatus == 0 else {
      throw NewPackageError.generateFailed(status: process.terminationStatus)
    }
  }
}

NewPackage.main()
