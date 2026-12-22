// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Testing

@testable import NewPackage

struct PackageGroupTests {
  @Test(
    arguments: [
      (PackageGroup.features, "Features"),
      (.core, "Core"),
      (.design, "Design"),
      (.interfaces, "Interfaces"),
    ]
  )
  func `maps each group to its directory under Packages`(group: PackageGroup, directory: String) {
    #expect(group.directory == directory)
  }

  @Test func `features only allow the ui-domain layout and default to it`() {
    #expect(PackageGroup.features.allowedLayouts == [.uiDomain])
    #expect(PackageGroup.features.defaultLayout == .uiDomain)
  }

  @Test func `core allows both layouts and defaults to plain`() {
    #expect(PackageGroup.core.allowedLayouts == [.plain, .uiDomain])
    #expect(PackageGroup.core.defaultLayout == .plain)
  }

  @Test(arguments: [PackageGroup.design, .interfaces])
  func `design and interfaces only allow the plain layout`(group: PackageGroup) {
    #expect(group.allowedLayouts == [.plain])
    #expect(group.defaultLayout == .plain)
  }
}
