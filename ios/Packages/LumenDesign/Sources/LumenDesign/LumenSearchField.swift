//
//  LumenSearchField.swift
//  LumenDesign
//
//  The Library's search field: a 44pt capsule with a hairline edge.
//
//  Also the pattern for using SwiftUIX (see Kit.swift): the kit's
//  `CocoaTextField` gives the behaviour (focus, the keyboard's Search key,
//  no autocorrection), and AppColors, AppFonts and AppLine give the look.
//

#if os(iOS)
import SwiftUI
import SwiftUIX

public struct LumenSearchField: View {
    let prompt: String
    @Binding var text: String
    let onSubmit: () -> Void

    /// Grows with the phone's text size, inside the app's cap
    @ScaledMetric(relativeTo: .body) private var size: CGFloat = 16

    public init(_ prompt: String, text: Binding<String>, onSubmit: @escaping () -> Void = {}) {
        self.prompt = prompt
        self._text = text
        self.onSubmit = onSubmit
    }

    public var body: some View {
        HStack(spacing: 10) {
            AppIcon("ph-magnifying-glass", size: 16)
                .foregroundStyle(AppColors.gold)
                .accessibilityHidden(true)

            CocoaTextField(text: $text, onCommit: onSubmit) { Text(verbatim: "") }
                .font(AppFonts.bodyUIFont(size))
                .foregroundColor(AppColors.cream)
                .autocapitalization(.none)
                .spellCheckingType(.no)
                .returnKeyType(.search)
                .tint(AppColors.gold)
                .accessibilityLabel(prompt)
                .background(alignment: .leading) {
                    if text.isEmpty {
                        Text(prompt)
                            .font(AppFonts.italicFont(16))
                            .foregroundStyle(AppColors.textSecondary)
                            .lineLimit(1)
                            .accessibilityHidden(true)
                    }
                }

            if !text.isEmpty {
                Button { text = "" } label: {
                    AppIcon("ph-x", size: 12)
                        .foregroundStyle(AppColors.textSecondary)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(QuietGlyphButtonStyle())
                .accessibilityLabel(String(localized: "Clear search", comment: "VoiceOver: empties the search field"))
            }
        }
        .padding(.leading, 16)
        .padding(.trailing, text.isEmpty ? 16 : 0)
        .frame(height: 44)
        .overlay(Capsule().strokeBorder(AppColors.hairline, lineWidth: AppLine.hairline))
    }
}
#endif
