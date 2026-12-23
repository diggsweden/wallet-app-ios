// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Foundation
import SwiftAccessMechanism

public struct OnboardingActions {
  let signIn: (String) async throws -> Void
  let resetSession: () async throws -> Void
  let saveHsmServerParameters: (ServerParameters) async throws -> Void
  let saveBackendGeneration: (Int) async throws -> Void

  public init(
    signIn: @escaping (String) async throws -> Void,
    resetSession: @escaping () async throws -> Void,
    saveHsmServerParameters: @escaping (ServerParameters) async throws -> Void,
    saveBackendGeneration: @escaping (Int) async throws -> Void,
  ) {
    self.signIn = signIn
    self.resetSession = resetSession
    self.saveHsmServerParameters = saveHsmServerParameters
    self.saveBackendGeneration = saveBackendGeneration
  }
}
