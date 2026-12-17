// SPDX-FileCopyrightText: 2026 Digg - Agency for digital government
//
// SPDX-License-Identifier: EUPL-1.2

import CredentialInterfaces
import DesignSystem
import SwiftUI

struct PresentationRequiredCardView: View {
  @Environment(\.theme) private var theme
  @State private var isExpanded = false

  let title: String
  let claims: [ClaimUiModel]
  let issuerLogoUrl: URL?

  init(
    title: String,
    claims: [ClaimUiModel],
    issuerLogoUrl: URL? = nil,
  ) {
    self.title = title
    self.claims = claims
    self.issuerLogoUrl = issuerLogoUrl
  }

  var body: some View {
    // swiftlint:disable:next closure_body_length
    VStack(alignment: .leading, spacing: .zero) {
      Button {
        withAnimation(.smooth) {
          isExpanded.toggle()
        }
      } label: {
        HStack(alignment: .top, spacing: Constants.contentSpacing) {
          if let issuerLogoUrl {
            issuerLogoView(issuerLogoUrl)
          }

          VStack(alignment: .leading, spacing: Constants.titleSpacing) {
            Text(title)
              .textStyle(.h5)

            if !isExpanded {
              PresentationClaimPreviewView(claims: claims)
                .transition(.opacity)
            }
          }
          .frame(maxWidth: .infinity, alignment: .leading)

          chevronView
        }
        .multilineTextAlignment(.leading)
        .padding([.horizontal, .top], Constants.padding)
        .padding(.bottom, isExpanded ? Constants.expandedHeaderBottomPadding : Constants.padding)
        .contentShape(Rectangle())
      }
      .buttonStyle(.plain)
      .accessibilityHint(accessibilityHint)

      if isExpanded {
        PresentationClaimListView(claims: claims)
          .padding(.horizontal, Constants.padding)
          .padding(.bottom, Constants.expandedListBottomPadding)
          .transition(.opacity)
      }
    }
    .background(
      theme.colors.backgroundPage,
      in: RoundedRectangle(cornerRadius: Constants.cornerRadius),
    )
    .clipShape(RoundedRectangle(cornerRadius: Constants.cornerRadius))
    .overlay {
      RoundedRectangle(cornerRadius: Constants.cornerRadius)
        .stroke(theme.colors.borderSubtle, lineWidth: Constants.borderWidth)
    }
  }
}

private extension PresentationRequiredCardView {
  enum Constants {
    static let contentSpacing: CGFloat = 12
    static let titleSpacing: CGFloat = 4
    static let padding: CGFloat = 16
    static let expandedHeaderBottomPadding: CGFloat = 12
    static let expandedListBottomPadding: CGFloat = 8
    static let cornerRadius: CGFloat = 20
    static let borderWidth: CGFloat = 1
    static let issuerLogoSize: CGFloat = 26
    static let chevronTopPadding: CGFloat = 4
    static let chevronRotation: CGFloat = 180
  }

  var accessibilityHint: LocalizedStringKey {
    isExpanded ? "Visa färre uppgifter" : "Visa alla uppgifter"
  }

  @ContentBuilder
  var chevronView: some View {
    Image(systemName: "chevron.down")
      .foregroundStyle(theme.colors.textSecondary)
      .rotationEffect(.degrees(isExpanded ? Constants.chevronRotation : .zero))
      .padding(.top, Constants.chevronTopPadding)
      .accessibilityHidden(true)
  }

  @ContentBuilder
  func issuerLogoView(_ url: URL) -> some View {
    AsyncImage(url: url, transaction: Transaction(animation: .smooth)) { phase in
      switch phase {
        case let .success(image):
          image
            .resizable()
            .scaledToFit()

        default:
          EmptyView()
      }
    }
    .frame(width: Constants.issuerLogoSize, height: Constants.issuerLogoSize)
    .accessibilityHidden(true)
  }
}

#Preview("Many claims") {
  PresentationRequiredCardView(
    title: "ID-uppgifter",
    claims: [
      "Förnamn", "Efternamn", "Födelsedatum", "Personnummer", "Födelseort",
      "Födelseland", "Kön", "Över 18 år", "Utfärdat", "Giltigt till",
    ]
    .map { ClaimUiModel(id: $0, displayName: $0, value: .string("Exempel")) },
    issuerLogoUrl: URL(string: "https://dela.digg.se/img/sr-logo-color.png"),
  )
  .padding()
  .themed
}

#Preview("Few claims") {
  PresentationRequiredCardView(
    title: "Mobilt körkort",
    claims: ["Porträtt", "Behörigheter", "Giltigt till"]
      .map { ClaimUiModel(id: $0, displayName: $0, value: .string("Exempel")) },
  )
  .padding()
  .themed
}
