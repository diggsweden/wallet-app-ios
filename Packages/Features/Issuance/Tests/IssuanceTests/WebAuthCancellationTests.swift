// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import AuthenticationServices
import Testing

@testable import Issuance

struct WebAuthCancellationTests {
  @Test func `a cancelled login is a web auth cancellation`() {
    let error = ASWebAuthenticationSessionError(.canceledLogin)

    #expect(error.isWebAuthCancellation)
  }

  @Test(
    arguments: [
      ASWebAuthenticationSessionError.Code.presentationContextNotProvided,
      .presentationContextInvalid,
    ]
  )
  func `other web auth session errors are not cancellations`(
    code: ASWebAuthenticationSessionError.Code
  ) {
    let error = ASWebAuthenticationSessionError(code)

    #expect(!error.isWebAuthCancellation)
  }

  @Test func `an unrelated error is not a web auth cancellation`() {
    #expect(!CancellationError().isWebAuthCancellation)
  }
}
