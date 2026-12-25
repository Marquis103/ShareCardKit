//
//  DefaultShareCardLayout.swift
//
//  Copyright © 2026 ShareCardKit. All rights reserved.
//

// Android: excluded — SwiftUI layout consumed by ShareCardRenderer's Darwin render path.
// Successor: server-side render adapter (primary) / Compose bitmap bridge (fallback) behind
// ShareCardRendering, W5.6.
#if !os(Android)

import SwiftUI

// MARK: - DefaultShareCardLayout

/// Aspect-adaptive layout that dispatches on `ShareCardSize.layoutAxis`:
/// `.wide` → 16:9 / OG layout, `.square` → stacked, `.tall` → 9:16 story.
///
/// Apps that need brand-specific styling should provide their own `View`
/// and call `ShareCardRenderer.render(_:size:)` directly — this layout is
/// the opinionated default, not the only option.
public struct DefaultShareCardLayout<Content: ShareableContent>: View {

    public let content: Content
    public let size: ShareCardSize
    public let appearance: ShareCardRenderOptions.Appearance
    public let typeface: ShareCardTypeface?

    public init(
        content: Content,
        size: ShareCardSize,
        appearance: ShareCardRenderOptions.Appearance = .dark,
        typeface: ShareCardTypeface? = nil
    ) {
        self.content = content
        self.size = size
        self.appearance = appearance
        self.typeface = typeface
    }

    public var body: some View {
        let style = ShareCardStyle.tokens(for: size, appearance: appearance, typeface: typeface)

        Group {
            switch size.layoutAxis {
            case .wide:
                WideShareCardLayout(content: content, style: style)
            case .square:
                SquareShareCardLayout(content: content, style: style)
            case .tall:
                TallShareCardLayout(content: content, style: style)
            }
        }
        .frame(width: size.dimensions.width, height: size.dimensions.height)
        .background(style.background)
        .overlay {
            // The light card's hairline edge, so it holds its shape on a white feed.
            // An overlay: the layout inside does not move.
            if style.edgeWidth > 0 {
                Rectangle().strokeBorder(style.divider, lineWidth: style.edgeWidth)
            }
        }
        .environment(\.colorScheme, appearance == .dark ? .dark : .light)
    }
}

// MARK: - ShareCardStyle

/// Internal token bundle. Layouts read padding / type / color from here so
/// the kit stays independent of any host app's theme. Sizes scale tokens
/// proportionally — a 1080×1080 card uses smaller paddings than a 1200×675
/// because they're drawn into less canvas.
///
/// The palette is the Ayes identity's, the same values as the app's
/// `design/tokens.json` and the server renderer's generated `tokens.ts`: a
/// graphite page, ink text, one amber stroke in the signature. A change there
/// is a kit release here.
struct ShareCardStyle {

    let background: Color
    let titleColor: Color
    let bodyColor: Color
    let mutedColor: Color
    let badgeFill: Color
    let badgeText: Color
    let divider: Color
    /// Amber: the mark's fifth stroke, never text.
    let signal: Color
    /// The light card's hairline edge; 0 on the dark card, whose page reaches the corners.
    let edgeWidth: CGFloat

    let typeface: ShareCardTypeface?

    let outerPadding: CGFloat
    let segmentSpacing: CGFloat
    let titleSize: CGFloat
    let subtitleSize: CGFloat
    let badgeSize: CGFloat
    let statusSize: CGFloat
    let footerSize: CGFloat
    let breakdownBarHeight: CGFloat
    let chipHeight: CGFloat

    /// Inter's cap height (1490 of 2048 units): the mark stands as tall as the capitals.
    static let capHeight: CGFloat = 1490 / 2048

    /// The signature's smallest type size: the glyph stands 16 pt there, the mark's
    /// minimum, and the word stays (the mark drops the word below 20).
    static let signatureMinSize: CGFloat = 22

    static func tokens(
        for size: ShareCardSize,
        appearance: ShareCardRenderOptions.Appearance,
        typeface: ShareCardTypeface? = nil
    ) -> ShareCardStyle {
        let isDark = appearance == .dark

        // tokens.json: background, textPrimary, textSecondary, textTertiary,
        // divider, control, signal.
        let bg      = Color(hex: isDark ? 0x0B0B0C : 0xFFFFFF)
        let title   = Color(hex: isDark ? 0xF2F2F3 : 0x0B0B0C)
        let body    = Color(hex: isDark ? 0xB4B4BC : 0x4A4A52)
        let muted   = Color(hex: isDark ? 0x94949C : 0x66666E)
        let divider = Color(hex: isDark ? 0x2E2E33 : 0xE2E2E6)
        let control = Color(hex: isDark ? 0x2A2A2E : 0xEBEBEE)
        let signal  = Color(hex: 0xF5A524)

        let minDim = min(size.dimensions.width, size.dimensions.height)

        return ShareCardStyle(
            background: bg,
            titleColor: title,
            bodyColor: body,
            mutedColor: muted,
            badgeFill: control,
            badgeText: title,
            divider: divider,
            signal: signal,
            edgeWidth: isDark ? 0 : 2,
            typeface: typeface,
            outerPadding: minDim * 0.06,
            segmentSpacing: minDim * 0.025,
            titleSize: minDim * (size.layoutAxis == .tall ? 0.075 : 0.07),
            subtitleSize: minDim * 0.035,
            badgeSize: minDim * 0.028,
            statusSize: minDim * 0.030,
            footerSize: minDim * 0.025,
            breakdownBarHeight: minDim * 0.045,
            chipHeight: minDim * 0.055
        )
    }

    /// A run's font: the host's face at `weight` when the typeface names one,
    /// else the system font at that weight. Fixed size: a card is an image.
    func font(_ size: CGFloat, _ weight: ShareCardTypeface.Weight, display: Bool = false) -> Font {
        if let name = typeface?.fontName(for: weight, display: display) {
            return .custom(name, fixedSize: size)
        }
        return .system(size: size, weight: weight.systemWeight)
    }
}

private extension ShareCardTypeface.Weight {
    var systemWeight: Font.Weight {
        switch self {
        case .regular: .regular
        case .medium: .medium
        case .semibold: .semibold
        case .bold: .bold
        case .heavy: .heavy
        }
    }
}

private extension Color {
    /// An opaque sRGB color from a 24-bit hex value, as `tokens.json` writes it.
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }
}

// MARK: - Shared subcomponents

/// The bill-number capsule: semibold, +0.01em, on the control fill with a divider edge.
struct ShareCardBadge: View {
    let text: String
    let style: ShareCardStyle
    var body: some View {
        Text(text)
            .font(style.font(style.badgeSize, .semibold))
            .tracking(style.badgeSize * 0.01)
            .foregroundStyle(style.badgeText)
            .padding(.horizontal, style.badgeSize * 0.7)
            .padding(.vertical, style.badgeSize * 0.35)
            .background(
                Capsule(style: .circular)
                    .fill(style.badgeFill)
            )
            .overlay(
                Capsule(style: .circular)
                    .strokeBorder(style.divider, lineWidth: 1)
            )
    }
}

struct ShareCardBreakdownBar: View {
    let segments: [ShareableBreakdownSegment]
    let height: CGFloat
    let cornerRadius: CGFloat
    let backgroundDivider: Color

    var body: some View {
        let total = max(1, segments.reduce(0) { $0 + $1.count })
        return GeometryReader { proxy in
            HStack(spacing: 0) {
                ForEach(segments) { segment in
                    Rectangle()
                        .fill(segment.color)
                        .frame(width: proxy.size.width * CGFloat(segment.count) / CGFloat(total))
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(backgroundDivider, lineWidth: 1)
            )
        }
        .frame(height: height)
    }
}

struct ShareCardBreakdownChips: View {
    let segments: [ShareableBreakdownSegment]
    let height: CGFloat
    let style: ShareCardStyle

    var body: some View {
        HStack(spacing: style.segmentSpacing) {
            ForEach(segments) { segment in
                HStack(spacing: height * 0.15) {
                    Text(segment.label)
                        .font(style.font(height * 0.42, .bold))
                        .foregroundStyle(segment.color)
                    Text("\(segment.count)")
                        .font(style.font(height * 0.42, .semibold))
                        .monospacedDigit()
                        .foregroundStyle(style.titleColor)
                }
                .padding(.horizontal, height * 0.35)
                .frame(height: height)
                .background(
                    Capsule(style: .circular)
                        .fill(segment.color.opacity(0.12))
                )
                .overlay(
                    Capsule(style: .circular)
                        .strokeBorder(segment.color.opacity(0.45), lineWidth: 1)
                )
            }
        }
    }
}

struct ShareCardFooter: View {
    let url: URL?
    let wordmark: String?
    let style: ShareCardStyle
    let alignment: HorizontalAlignment

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            if alignment == .trailing { Spacer(minLength: 0) }
            if let url {
                Text(url.absoluteString)
                    .font(style.font(style.footerSize, .regular))
                    .foregroundStyle(style.mutedColor)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
            Spacer(minLength: style.segmentSpacing)
            if let wordmark, !wordmark.isEmpty {
                ShareCardSignature(wordmark: wordmark, size: style.footerSize, style: style)
            }
            if alignment == .leading { Spacer(minLength: 0) }
        }
    }
}

/// The card's signature: the mark as tall as the capitals, a quarter of the type
/// size from the word, the word in the display cut at `.heavy`, −0.045em, in ink.
/// Amber is the mark's fifth stroke and nothing else. Never smaller than
/// `ShareCardStyle.signatureMinSize`.
struct ShareCardSignature: View {
    let wordmark: String
    let size: CGFloat
    let style: ShareCardStyle

    var body: some View {
        let size = max(size, ShareCardStyle.signatureMinSize)
        let glyphHeight = size * ShareCardStyle.capHeight
        HStack(alignment: .firstTextBaseline, spacing: size * 0.25) {
            ShareCardMark(ink: style.titleColor, signal: style.signal)
                .frame(width: glyphHeight * ShareCardMark.aspectRatio, height: glyphHeight)
                // The glyph stands on the baseline, as the capitals do.
                .alignmentGuide(.firstTextBaseline) { $0[.bottom] }
            Text(wordmark)
                .font(style.font(size, .heavy, display: true))
                .tracking(size * -0.045)
                .foregroundStyle(style.titleColor)
                .lineLimit(1)
                .fixedSize()
        }
    }
}

/// The mark alone: four strokes in ink, the fifth across them in amber. Drawn in
/// the mark's own 52 × 40 box (viewBox 28 34 52 40), round caps, stroke 6.
struct ShareCardMark: View {
    let ink: Color
    let signal: Color

    static let aspectRatio: CGFloat = 52 / 40

    var body: some View {
        Canvas { context, canvasSize in
            let scale = canvasSize.height / 40
            func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
                CGPoint(x: (x - 28) * scale, y: (y - 34) * scale)
            }
            let stroke = StrokeStyle(lineWidth: 6 * scale, lineCap: .round)

            var count = Path()
            for x: CGFloat in [39, 49, 59, 69] {
                count.move(to: point(x, 37))
                count.addLine(to: point(x, 71))
            }
            context.stroke(count, with: .color(ink), style: stroke)

            var fifth = Path()
            fifth.move(to: point(31, 67))
            fifth.addLine(to: point(77, 41))
            context.stroke(fifth, with: .color(signal), style: stroke)
        }
    }
}

#endif // !os(Android)
