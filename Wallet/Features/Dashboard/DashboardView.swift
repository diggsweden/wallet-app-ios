// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import CredentialInterfaces
import DesignSystem
import SwiftAccessMechanism
import SwiftUI
import UIComponents

struct DashboardView: View {
  let pid: SavedCredential?
  let credentials: [SavedCredential]
  let actions: DashboardActions
  @Environment(\.openURL) private var openURL
  @Environment(\.theme) private var theme

  var body: some View {
    SoftEdgeScrollView {
      VStack(
        alignment: .center,
        spacing: Constants.parentStackPadding,
      ) {
        WalletTitleView()
          .padding(.top, 20)

        if let pid {
          PidCardView(credential: pid) {
            actions.onOpenCredential(pid)
          }
          .padding(5)
        }

        if !credentials.isEmpty {
          VStack(
            alignment: .leading,
            spacing: Constants.credentialsStackPadding,
          ) {
            Text("Handlingar")
              .textStyle(.h2)
            ForEach(credentials, id: \.self) { credential in
              DocumentCardView(credential: credential) {
                actions.onOpenCredential(credential)
              }
            }
          }
        }
      }
      .padding(.horizontal, theme.horizontalPadding)
    }
    .toolbar {
      ToolbarItem(placement: .topBarTrailing) {
        Button {
          openURL(AppConfig.pidIssuerUrl)
        } label: {
          Image(systemName: "plus")
            .accessibilityLabel("Lägg till dokument")
        }
      }
      if #available(iOS 26.0, *) {
        ToolbarSpacer(.fixed, placement: .topBarTrailing)
      }
      ToolbarItem(placement: .topBarTrailing) {
        Button {
          actions.onOpenSettings()
        } label: {
          Image(systemName: "gearshape")
            .accessibilityLabel("Inställningar")
        }
      }
    }
    .primaryActionBar(
      "Skanna QR-Kod",
      icon: "qrcode.viewfinder",
      horizontalPadding: Constants.qrCodeButtonPadding,
    ) {
      actions.onScan()
    }
    .background(.clear)
    .navigationBarTitleDisplayMode(.inline)
  }
}

private extension DashboardView {
  enum Constants {
    static let parentStackPadding: CGFloat = 30
    static let credentialsStackPadding: CGFloat = 20
    static let qrCodeButtonPadding: CGFloat = 84
  }
}

#if DEBUG
  // swiftlint:disable async_without_await
  private struct PreviewHSMTransport: HSMTransport {
    func registerState(
      publicKey: JwkKey,
      overwrite: Bool,
      ttl: String?,
    ) async throws -> RegisterStateResponse {
      RegisterStateResponse(devAuthorizationCode: nil)
    }

    func perform(_ request: HSMRequest, operation: HSMOperation) async throws -> Data { Data() }
  }
  // swiftlint:enable async_without_await

  #Preview {
    NavigationStack {
      DashboardView(
        pid: .previewPidCredential,
        credentials: [],
        actions: .init(
          onOpenSettings: {},
          onScan: {},
          onOpenCredential: { _ in },
        ),
      )
      .defaultScreenStyle
      .themed
    }
  }

  #Preview("PID + Flera Dokument") {
    NavigationStack {
      DashboardView(
        pid: .previewPidCredential,
        credentials: [
          .previewCredential(named: "Körkort"),
          .previewCredential(named: "Handlingar"),
          .previewCredential(named: "Biljetter"),
        ],
        actions: .init(
          onOpenSettings: {},
          onScan: {},
          onOpenCredential: { _ in },
        ),
      )
      .defaultScreenStyle
      .themed
    }
  }
#endif

private extension SavedCredential {
  static let previewPidCredential = SavedCredential(
    issuer: IssuerDisplay(name: "Digg", info: "Svensk e-legitimation", imageUrl: nil),
    compactSerialized: "",
    claimDisplayNames: [
      "given_name": "Förnamn",
      "family_name": "Efternamn",
    ],
    claimsCount: 2,
    issuedAt: .now,
    type: CredentialType.pid.rawValue,
    keyId: "kid",
    displayData: nil,
  )

  static func previewCredential(named name: String) -> SavedCredential {
    SavedCredential(
      issuer: IssuerDisplay(name: "Digg", info: "Digital plånbok", imageUrl: nil),
      compactSerialized: "",
      claimDisplayNames: [:],
      claimsCount: 4,
      issuedAt: .now,
      type: "preview.\(name.lowercased())",
      keyId: "nyckel",
      displayData: CredentialDisplayData(name: name),
    )
  }
}
