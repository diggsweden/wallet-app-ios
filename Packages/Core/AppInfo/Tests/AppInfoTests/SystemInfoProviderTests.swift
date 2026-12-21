// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Testing

@testable import AppInfo

struct SystemInfoProviderTests {
  @Test func `snapshot reports the OS version as three numbers and a device model`() {
    let snapshot = SystemInfoProvider.shared.snapshot()

    #expect(snapshot.iosVersion.wholeMatch(of: /\d+\.\d+\.\d+/) != nil)
    #expect(!snapshot.deviceModel.isEmpty)
    #expect(!snapshot.network.isEmpty)
  }
}
