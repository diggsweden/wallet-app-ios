# AGENTS.md

Guide for coding agents in this repo. Keep it short: add only what an agent
cannot learn quickly from the code.

## Project

iOS wallet app by Digg (Swedish Agency for Digital Government), EUPL-1.2.
Issues credentials with OpenID4VCI and presents them with OpenID4VP. Credentials
are SD-JWT VC. Proofs are signed by a remote HSM (`SwiftAccessMechanism`).
Stack: iOS 17.6+, Xcode 27.2+, Swift 6, SwiftUI, SwiftData.

## Layout

- `Wallet/`: app target, the composition root. It creates the dependencies,
  owns navigation and wires the feature packages together: `AppConfig`,
  `App/` (`WalletApp`, `AppRootView`, `OnboardingFlowView`, `UserViewModel`),
  `Bootstrap/` (app start-up and the account reset screen) and `Navigation/`
  (`Route`, `Router` and deeplinks).
- `Packages/`: local SwiftPM packages that hold everything else: feature
  screens and view models, protocol, crypto, network and storage logic. No
  package depends on the app.
  - `Interfaces/`: contracts that other packages and the app depend on
    - `OpenId4VCInterface`: flow contracts the app consumes
      (`VerifiableCredentialIssuing`, `PresentationFlow`, `ProofSigner`)
    - `CredentialInterfaces`: shared credential and claim models
    - `WalletGatewayInterface`: protocols and errors the gateway exposes
    - `ErrorReportingInterface`: `ErrorInfo`, the data an error report shows,
      and `ErrorDetailsProviding`, which error types adopt to describe
      themselves
  - `Core/`: shared logic that features and the app build on
    - `SdJwt`: SD-JWT VC parsing into claims
    - `Trust`: registration certificates, trust lists, validation
    - `Jose`: JWT/JWE, JWK, DPoP
    - `WalletNetworking`: `NetworkClient` and request authorization
    - `WalletGateway`: OpenAPI-generated gateway client and session auth
    - `User`: SwiftData `UserStore`, versioned schemas and migrations
    - `AppInfo`: app version, OS version, device model and network type
    - `ErrorReporting`: `CaughtError` and its mapping to `ErrorInfo`
    - `WalletSecurity`: keychain key stores, the HSM proof signer, the session
      signer and the attestation providers
  - `Features/`: one package per feature
    - `Issuance`: issuance screens and view model, plus the OpenID4VCI
      session under `OpenId4VCI/`
    - `Presentation`: presentation screens and view model, plus the
      OpenID4VP session under `OpenId4VP/`
    - `Onboarding`: onboarding screens, wallet setup and PIN setup
    - `Dashboard`: dashboard, credential cards and credential details
    - `Settings`: settings and about screens
    - `QRScanner`: QR code scanner UI
  - `Design/`: `DesignSystem` (theme, colors, text styles) and `UIComponents`
    (reusable views and modifiers)
  - `WalletMacros`: Swift macros
- `WalletTests/`, `WalletSnapshotTests/`, `WalletUITests/`: app test targets.
- `Configurations/`: xcconfig files. `scripts/`: lint, hooks, scaffolding.

## Build and test

- `Wallet.xcodeproj` is generated from `project.yml` and not tracked. Run
  `just generate` after editing `project.yml` or adding/removing files.
- Use `Wallet.xcworkspace`, never the `.xcodeproj`.
- Schemes: `Wallet Demo` (sandbox), `Wallet Demo Localhost`, `WalletTests`,
  `WalletSnapshotTests`, `PackageTests` (all package test targets).
- Simulator: any iPhone on the iOS version bundled with your Xcode.
- If an Xcode MCP server is available, use it to build and test.
- `swift test` does not work for packages. Use the `PackageTests` scheme.
- SwiftLint runs `--strict` as a pre-build step over `Packages/` too, so a lint
  error anywhere fails the app build. Use `just lint` to check and `just fix` to
  auto-fix.
- Local setup: `just install` installs tools and git hooks (pre-commit lint,
  `xcodegen` on checkout/merge) and copies the gitignored `Config-*.xcconfig`
  files from `*.example`. `API_KEY` in them must be filled in by hand.

## Rules

- Commits use Conventional Commits (`feat:`, `fix:`, `chore:`, ...), with a
  short one-line subject.
- Commit with `git commit -s` (sign-off). Commits must also be
  cryptographically signed: never pass `--no-gpg-sign`.
- Never skip hooks with `--no-verify`.
- Work on a branch. Pushing from `main` is blocked.
- Every new file needs REUSE licensing or `just lint-license` fails. Code
  (`.swift`, `.sh`) gets the SPDX header copied verbatim from an existing
  file of that type (EUPL-1.2, current year). Docs and config files are covered
  by globs in `REUSE.toml` (CC0-1.0); add a path there if none matches.
- Never commit `Configurations/Config-Debug.xcconfig`,
  `Configurations/Config-Localhost.xcconfig` or API keys.
- No code comments unless absolutely necessary.
- Create packages with `just new-package <Name> --group <group>` (`features`,
  `core`, `design` or `interfaces`; see `just new-package --help`). It registers
  the package in `project.yml` (`packages`, `WalletDemo` dependencies,
  `PackageTests`) and runs `just generate`.
- Feature packages use the `ui-domain` layout: views under `UI/`, view models,
  models and business logic under `Domain/`. Files under `Domain/` must not
  import SwiftUI (lint rule).
- Interface packages may only declare structs, enums, protocols and
  typealiases, and only import Foundation and other interface packages (lint
  rules; `…TestSupport` targets are exempt).
- In feature packages only files under `OpenId4VCI/` or `OpenId4VP/` may
  import `OpenID4VCI`, `OpenID4VP` or `JOSESwift` (lint rule).
- A SwiftData schema change needs a new schema version: scaffold it with
  `just migrate`.

## Conventions

- New screens, view models and flow logic go in a package under `Packages/`,
  not in `Wallet/`. The app only creates dependencies and passes them to the
  features.
- A feature package never imports another feature package. When one feature
  needs another, the app passes it in as a view or a closure (see
  `OnboardingFlowView`).
- Only `AppRootView` uses the `Router`. A feature never navigates to another
  feature itself: it calls a closure the app passes in (`onOpenSettings`,
  `onDismiss`, ...).
- A type that takes three or more closures groups them in an `…Actions`
  struct (`DashboardActions`, `IssuanceActions`). One or two stay plain
  parameters.
- Put test fakes in the `…TestSupport` target of the package that owns the
  protocol (e.g. `WalletNetworkingTestSupport`), so tests can import them
  without dependency cycles.

## More

`README.md` (setup), `just --list` (all tasks), `project.yml` (targets,
schemes, dependencies), `.swiftlint.yml` and `.swift-format` (style).
