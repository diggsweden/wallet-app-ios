// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import ErrorReportingInterface
import SwiftUI

extension ErrorView {
  public struct ViewModel: Sendable {
    let image: ImageResource
    let title: LocalizedStringResource
    let subtitle: LocalizedStringResource
    let primaryButton: ButtonModel
    let secondaryButton: ButtonModel?
    let linkButton: ButtonModel?
    let onDismiss: (@Sendable () -> Void)?
    let errorInfo: ErrorInfo?

    public init(
      image: ImageResource? = nil,
      title: LocalizedStringResource = "Hoppsan! Nånting gick fel",
      subtitle: LocalizedStringResource =
        "Vi kunde inte visa innehållet just nu, försök gärna igen senare.",
      primaryButton: ButtonModel,
      secondaryButton: ButtonModel? = nil,
      linkButton: ButtonModel? = nil,
      onDismiss: (@Sendable () -> Void)? = nil,
      errorInfo: ErrorInfo? = nil,
    ) {
      self.image = image ?? ImageResource(name: "phoneError", bundle: .module)
      self.title = title
      self.subtitle = subtitle
      self.primaryButton = primaryButton
      self.secondaryButton = secondaryButton
      self.linkButton = linkButton
      self.onDismiss = onDismiss
      self.errorInfo = errorInfo
    }
  }

  public struct ButtonModel: Sendable {
    let label: LocalizedStringResource
    let accessibilityHint: LocalizedStringResource
    let action: @Sendable () -> Void

    public init(
      label: LocalizedStringResource,
      accessibilityHint: LocalizedStringResource,
      action: @escaping @Sendable () -> Void,
    ) {
      self.label = label
      self.accessibilityHint = accessibilityHint
      self.action = action
    }
  }
}

extension ErrorView.ButtonModel {
  public init(
    label: LocalizedStringResource,
    accessibilityHint: LocalizedStringResource,
    asyncAction: (@Sendable () async -> Void)?,
  ) {
    self.init(
      label: label,
      accessibilityHint: accessibilityHint,
      action: {
        Task {
          await asyncAction?()
        }
      },
    )
  }

  public init(
    label: LocalizedStringResource,
    accessibilityHint: LocalizedStringResource,
    asyncThrowingAction: (@Sendable () async throws -> Void)?,
    onError: @escaping @Sendable () -> Void,
  ) {
    self.init(
      label: label,
      accessibilityHint: accessibilityHint,
      action: {
        Task {
          do {
            try await asyncThrowingAction?()
          } catch {
            onError()
          }
        }
      },
    )
  }

  public init(
    label: LocalizedStringResource,
    accessibilityHint: LocalizedStringResource,
    throwingAction: (@Sendable () throws -> Void)?,
    onError: @escaping @Sendable (Error) -> Void,
  ) {
    self.init(
      label: label,
      accessibilityHint: accessibilityHint,
      action: {
        do {
          try throwingAction?()
        } catch {
          onError(error)
        }
      },
    )
  }
}

extension ErrorView.ViewModel {
  static var defaultPreview: Self {
    Self(
      title: "Hoppsan! Nånting gick fel",
      subtitle: "Vi kunde inte visa innehållet just nu, försök gärna igen senare.",
      primaryButton: .init(
        label: "Försök igen",
        accessibilityHint: "Använd knappen för att försöka igen",
        action: {},
      ),
      linkButton: .init(
        label: "Få hjälp",
        accessibilityHint: "Använd knappen för att få mer hjälp",
        action: {},
      ),
      onDismiss: {},
      errorInfo: .mock,
    )
  }
}
