// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import Dashboard
import Issuance
import Presentation
import QRScanner
import Settings
import SwiftAccessMechanism
import SwiftUI
import Trust
import UIComponents
import User
import WalletGatewayInterface

struct AppRootView: View {
  private let gatewayApiClient: any GatewayApi & HSMTransport
  private let trustStore: any TrustStoreInterface
  @State private var userViewModel: UserViewModel
  @State private var router = Router()
  @Environment(\.openURL) private var openURL

  init(appDependencies: AppDependencies) {
    _userViewModel = State(wrappedValue: appDependencies.userViewModel)
    self.gatewayApiClient = appDependencies.gatewayApiClient
    self.trustStore = appDependencies.trustStore
  }

  var body: some View {
    NavigationStack(path: $router.navigationPath) {
      rootView
        .defaultScreenStyle
        .navigationDestination(for: Route.self, destination: destinationContent)
    }
    .sheet(item: $router.presentedSheet, content: sheetContent)
    .fullScreenCover(item: $router.presentedFullScreenCover, content: fullScreenCoverContent)
    .onOpenURL(perform: handleOpenURL)
  }
}

// MARK: - Child views
private extension AppRootView {
  @ViewBuilder
  var rootView: some View {
    let user = userViewModel.user
    if !userViewModel.isOnboardingCompleted {
      OnboardingFlowView(
        gatewayApiClient: gatewayApiClient,
        trustStore: trustStore,
        userViewModel: userViewModel,
        onOpenSettings: { router.presentedSheet = .settings },
      )
    } else {
      DashboardView(
        pid: user.credentials.first,
        credentials: Array(user.credentials.dropFirst()),
        actions: .init(
          onOpenSettings: { router.presentedSheet = .settings },
          onAddDocument: { openURL(AppConfig.pidIssuerUrl) },
          onScan: { router.presentedFullScreenCover = .camera },
          onOpenCredential: { credential in
            router.go(to: .credentialDetails(credential))
          },
        ),
      )
    }
  }
}

// MARK: - Deeplink
private extension AppRootView {
  @ContentBuilder
  func destinationContent(for route: Route) -> some View {
    Group {
      switch route {
        case .issuance(let url):
          IssuanceViewWrapper(
            url: url,
            gatewayApiClient: gatewayApiClient,
            hsmServerParameters: userViewModel.user.hsmServerParameters,
            trustStore: trustStore,
            actions: .init(
              onSaveCredential: userViewModel.saveCredential,
              onComplete: { router.pop() },
              onDismiss: { router.pop() },
            ),
          )

        case .credentialDetails(let credential):
          CredentialDetailsView(credential: credential)
      }
    }
    .defaultScreenStyle
  }

  @ContentBuilder
  func sheetContent(for sheet: Router.Sheet) -> some View {
    switch sheet {
      case .settings:
        SettingsView(
          showsLogout: userViewModel.isOnboardingCompleted,
          onLogout: {
            try await userViewModel.signOut()
            router.reset()
          },
        )

      case .presentation(let url):
        PresentationView(
          url: url,
          credentials: userViewModel.user.credentials,
          hsmTransport: gatewayApiClient,
          hsmServerParameters: userViewModel.user.hsmServerParameters,
          trustStore: trustStore,
          onDismiss: { router.dismiss() },
        )
    }
  }

  @ContentBuilder
  func fullScreenCoverContent(for cover: Router.FullScreenCover) -> some View {
    switch cover {
      case .camera:
        WalletQRScannerView(
          onSuccess: { url in
            router.dismiss()
            handleOpenURL(url)
          },
          onDismiss: {
            router.dismiss()
          },
        )
    }
  }

  func handleOpenURL(_ url: URL) {
    guard let deeplink = Deeplink(url) else {
      return
    }

    router.open(deeplink)
  }
}
