// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import AppInfo
import ErrorReportingInterface
import Foundation
import Testing

@testable import ErrorReporting

@Suite("CaughtError extraction")
struct CaughtErrorTests {
  private let date = Date(timeIntervalSince1970: 1_700_000_000)

  private struct DetailedError: LocalizedError, ErrorDetailsProviding {
    var errorDetails = ErrorDetails()
    var errorDescription: String? { "Sessionen är ogiltig eller har gått ut." }
  }

  @Test("error that provides details keeps its code, message, endpoint and trace")
  func providedDetails() {
    let error = DetailedError(
      errorDetails: ErrorDetails(
        code: "500",
        message: "invalid_grant: expired",
        endpoint: "/v0/accounts",
        traceId: "txn-123",
      )
    )
    let caught = CaughtError(error, at: date)

    #expect(caught.code == "500")
    #expect(caught.message == "invalid_grant: expired")
    #expect(caught.endpoint == "/v0/accounts")
    #expect(caught.traceId == "txn-123")
    #expect(caught.occurredAt == date)
  }

  @Test("details without a message fall back to the error's own message")
  func detailsWithoutMessage() {
    let error = DetailedError(errorDetails: ErrorDetails(code: "500"))
    let caught = CaughtError(error, at: date)

    #expect(caught.code == "500")
    #expect(caught.message == "Sessionen är ogiltig eller har gått ut.")
  }

  @Test("details without a trace use the catch-site file and line as the trace")
  func appThrownTrace() {
    let caught = CaughtError(
      DetailedError(),
      at: date,
      file: "WalletDemo/WalletSetupViewModel.swift",
      line: 56,
    )

    #expect(caught.code == nil)
    #expect(caught.endpoint == nil)
    #expect(caught.traceId == "app-trace - WalletDemo/WalletSetupViewModel.swift:56")
  }

  @Test("unknown error falls back to its message")
  func fallback() {
    struct Boom: LocalizedError {
      var errorDescription: String? { "kaboom" }
    }
    let caught = CaughtError(Boom(), at: date, file: "WalletDemo/Flow.swift", line: 10)

    #expect(caught.code == nil)
    #expect(caught.message == "kaboom")
    #expect(caught.traceId == "app-trace - WalletDemo/Flow.swift:10")
  }

  @Test("ErrorInfo combines the caught primitives with the system snapshot")
  func combinesWithSystemSnapshot() {
    let system = SystemInfo(
      appVersion: "1.0 (1)",
      iosVersion: "26.0.0",
      deviceModel: "iPhone15,2",
      network: "Wi-Fi",
    )
    let caught = CaughtError(DetailedError(), at: date)
    let info = ErrorInfo(from: caught, system: system)

    #expect(info.message == "Sessionen är ogiltig eller har gått ut.")
    #expect(info.appVersion == "1.0 (1)")
    #expect(info.deviceModel == "iPhone15,2")
    #expect(info.network == "Wi-Fi")
    #expect(info.timestamp == ErrorInfo.timeFormatter.string(from: date))
  }

  @Test("errorInfo carries the caught primitives together with the current system info")
  func errorInfoFromCaughtError() {
    let caught = CaughtError(DetailedError(), at: date)
    let info = caught.errorInfo

    #expect(info.message == caught.message)
    #expect(info.traceId == caught.traceId)
    #expect(info.timestamp == ErrorInfo.timeFormatter.string(from: date))
    #expect(info.iosVersion?.isEmpty == false)
    #expect(info.deviceModel?.isEmpty == false)
  }
}
