// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation
import SwiftUI
import Testing

@testable import WalletDemo

struct RouterTests {
  private func makeUrl(_ name: String) throws -> URL {
    try #require(URL(string: "openid4vp://authorize?client_id=\(name)"))
  }

  private func path(_ routes: Route...) -> NavigationPath {
    var path = NavigationPath()
    for route in routes {
      path.append(route)
    }
    return path
  }

  @Test func `going to a route pushes that route on the navigation path`() throws {
    let router = Router()
    let url = try makeUrl("first")

    router.go(to: .issuance(url: url))

    #expect(router.navigationPath == path(.issuance(url: url)))
  }

  @Test func `an issuance deeplink pushes the issuance route for its url`() throws {
    let router = Router()
    let url = try makeUrl("first")

    router.open(.issuance(url))

    #expect(router.navigationPath == path(.issuance(url: url)))
    #expect(router.presentedSheet == nil)
  }

  @Test func `a presentation deeplink is presented as a sheet for its url`() throws {
    let router = Router()
    let url = try makeUrl("first")

    router.open(.presentation(url))

    #expect(router.navigationPath.isEmpty)
    guard case let .presentation(presented) = router.presentedSheet else {
      Issue.record("expected the presentation sheet")
      return
    }
    #expect(presented == url)
  }

  @Test func `pop removes only the last route`() throws {
    let router = Router()
    let first = try makeUrl("first")
    let second = try makeUrl("second")
    let third = try makeUrl("third")
    router.go(to: .issuance(url: first))
    router.go(to: .issuance(url: second))
    router.go(to: .issuance(url: third))

    router.pop()

    #expect(router.navigationPath == path(.issuance(url: first), .issuance(url: second)))
  }

  @Test func `popToRoot removes every route`() throws {
    let router = Router()
    router.go(to: .issuance(url: try makeUrl("first")))
    router.go(to: .issuance(url: try makeUrl("second")))

    router.popToRoot()

    #expect(router.navigationPath == NavigationPath())
  }

  @Test func `dismiss closes the sheet and the cover but keeps the navigation path`() throws {
    let router = Router()
    let url = try makeUrl("first")
    router.go(to: .issuance(url: url))
    router.presentedSheet = .settings
    router.presentedFullScreenCover = .camera

    router.dismiss()

    #expect(router.presentedSheet == nil)
    #expect(router.presentedFullScreenCover == nil)
    #expect(router.navigationPath == path(.issuance(url: url)))
  }

  @Test func `reset clears the navigation path, the sheet and the cover`() throws {
    let router = Router()
    router.go(to: .issuance(url: try makeUrl("first")))
    router.presentedSheet = .settings
    router.presentedFullScreenCover = .camera

    router.reset()

    #expect(router.navigationPath == NavigationPath())
    #expect(router.presentedSheet == nil)
    #expect(router.presentedFullScreenCover == nil)
  }
}
