// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Testing

@testable import NewPackage

struct PackageTemplateTests {
  @Test func `plain layout creates a single source file`() {
    let template = PackageTemplate(name: "Credentials", layout: .plain, dependencies: [])

    #expect(
      template.files.map(\.path) == [
        "Package.swift",
        ".gitignore",
        "Sources/Credentials/Credentials.swift",
        "Tests/CredentialsTests/CredentialsTests.swift",
      ]
    )
  }

  @Test func `ui-domain layout creates a view and a view model placeholder`() {
    let template = PackageTemplate(name: "Onboarding", layout: .uiDomain, dependencies: [])

    #expect(
      template.files.map(\.path) == [
        "Package.swift",
        ".gitignore",
        "Sources/Onboarding/UI/OnboardingView.swift",
        "Sources/Onboarding/Domain/OnboardingViewModel.swift",
        "Tests/OnboardingTests/OnboardingTests.swift",
      ]
    )
  }

  @Test func `view placeholder declares a public view named after the package`() throws {
    let template = PackageTemplate(name: "Onboarding", layout: .uiDomain, dependencies: [])

    let view = try contents(of: "Sources/Onboarding/UI/OnboardingView.swift", in: template)

    #expect(view.contains("import SwiftUI"))
    #expect(view.contains("public struct OnboardingView: View {"))
  }

  @Test func `view model placeholder does not import SwiftUI`() throws {
    let template = PackageTemplate(name: "Onboarding", layout: .uiDomain, dependencies: [])

    let viewModel = try contents(
      of: "Sources/Onboarding/Domain/OnboardingViewModel.swift",
      in: template,
    )

    #expect(viewModel.contains("import Observation"))
    #expect(viewModel.contains("final class OnboardingViewModel {}"))
    #expect(!viewModel.contains("SwiftUI"))
  }

  @Test func `every Swift file starts with the license header`() {
    let template = PackageTemplate(name: "Onboarding", layout: .uiDomain, dependencies: [])

    for file in template.files where file.path.hasSuffix(".swift") {
      #expect(file.contents.hasPrefix("// SPDX-FileCopyrightText: "), "\(file.path)")
      #expect(file.contents.contains("// SPDX-License-Identifier: EUPL-1.2"), "\(file.path)")
    }
  }

  @Test func `manifest lists each dependency as a package and a product`() throws {
    let template = PackageTemplate(
      name: "Credentials",
      layout: .plain,
      dependencies: [
        LocalDependency(name: "Jose", relativePath: "../Jose"),
        LocalDependency(name: "Theme", relativePath: "../../Design/Theme"),
      ],
    )

    let manifest = try contents(of: "Package.swift", in: template)

    #expect(manifest.contains(#".package(name: "Jose", path: "../Jose"),"#))
    #expect(manifest.contains(#".package(name: "Theme", path: "../../Design/Theme"),"#))
    #expect(manifest.contains(#".product(name: "Jose", package: "Jose"),"#))
    #expect(manifest.contains(#".product(name: "Theme", package: "Theme"),"#))
  }

  @Test func `manifest has no dependencies section without dependencies`() throws {
    let template = PackageTemplate(name: "Credentials", layout: .plain, dependencies: [])

    let manifest = try contents(of: "Package.swift", in: template)

    #expect(!manifest.contains(".package("))
    #expect(manifest.contains(#"dependencies: ["Credentials"],"#))
  }

  private func contents(of path: String, in template: PackageTemplate) throws -> String {
    try #require(template.files.first { $0.path == path }).contents
  }
}
