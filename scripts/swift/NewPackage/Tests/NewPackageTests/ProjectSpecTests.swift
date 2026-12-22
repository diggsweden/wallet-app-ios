// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Testing

@testable import NewPackage

struct ProjectSpecTests {
  private static let project = """
    name: Wallet

    packages:
      WalletMacros:
        path: Packages/WalletMacros
      Jose:
        path: Packages/Core/Jose
        group: Packages/Core

    targets:
      WalletDemo:
        type: application
        dependencies:
          - package: Jose
            product: Jose

    schemes:
      PackageTests:
        build:
          targets:
            WalletDemo: none
        test:
          gatherCoverageData: true
          targets:
            - package: Jose/JoseTests

    """

  @Test func `registers the package with its group, app dependency and test target`() throws {
    var spec = ProjectSpec(contents: Self.project)

    try spec.registerPackage(named: "Onboarding", inGroup: "Features")

    #expect(
      spec.contents == """
        name: Wallet

        packages:
          WalletMacros:
            path: Packages/WalletMacros
          Jose:
            path: Packages/Core/Jose
            group: Packages/Core
          Onboarding:
            path: Packages/Features/Onboarding
            group: Packages/Features

        targets:
          WalletDemo:
            type: application
            dependencies:
              - package: Jose
                product: Jose
              - package: Onboarding
                product: Onboarding

        schemes:
          PackageTests:
            build:
              targets:
                WalletDemo: none
            test:
              gatherCoverageData: true
              targets:
                - package: Jose/JoseTests
                - package: Onboarding/OnboardingTests

        """
    )
  }

  @Test(arguments: ["WalletMacros", "Jose"])
  func `finds a registered package in any group`(name: String) {
    let spec = ProjectSpec(contents: Self.project)

    #expect(spec.isRegistered(name))
  }

  @Test(arguments: ["Onboarding", "Jos", "JoseTests", "WalletDemo"])
  func `does not find a package that is not registered`(name: String) {
    let spec = ProjectSpec(contents: Self.project)

    #expect(!spec.isRegistered(name))
  }

  @Test func `finds the package after registering it`() throws {
    var spec = ProjectSpec(contents: Self.project)

    try spec.registerPackage(named: "Onboarding", inGroup: "Features")

    #expect(spec.isRegistered("Onboarding"))
  }

  @Test(
    arguments: [
      "name: Wallet\n",
      "name: Wallet\n\npackages:\n  Jose:\n    path: Packages/Core/Jose\n",
    ]
  )
  func `fails when a section is missing from the project`(contents: String) {
    var spec = ProjectSpec(contents: contents)

    #expect(throws: NewPackageError.self) {
      try spec.registerPackage(named: "Onboarding", inGroup: "Features")
    }
  }
}
