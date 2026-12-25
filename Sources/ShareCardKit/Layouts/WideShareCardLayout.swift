//
//  WideShareCardLayout.swift
//
//  Copyright © 2026 ShareCardKit. All rights reserved.
//

// Android: excluded — SwiftUI layout consumed by ShareCardRenderer's Darwin render path.
// Successor: server-side render adapter (primary) / Compose bitmap bridge (fallback) behind
// ShareCardRendering, W5.6.
#if !os(Android)

import SwiftUI

// MARK: - WideShareCardLayout

/// 16:9 / OG layout. Title + subtitle dominate the left ~⅔. Breakdown bar
/// and signature anchor the right ~⅓ so the card stays scannable in feed
/// previews where only the leading edge is visible above the fold.
struct WideShareCardLayout<Content: ShareableContent>: View {

    let content: Content
    let style: ShareCardStyle

    var body: some View {
        HStack(alignment: .top, spacing: style.outerPadding) {
            VStack(alignment: .leading, spacing: style.segmentSpacing) {

                if let badge = content.badge, !badge.isEmpty {
                    ShareCardBadge(text: badge, style: style)
                }

                Text(content.title)
                    .font(style.font(style.titleSize, .heavy, display: true))
                    .tracking(style.titleSize * -0.03)
                    .foregroundStyle(style.titleColor)
                    .lineSpacing(style.titleSize * 0.06)
                    .lineLimit(3)
                    .truncationMode(.tail)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)

                if let subtitle = content.subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(style.font(style.subtitleSize, .medium))
                        .foregroundStyle(style.bodyColor)
                        .lineLimit(2)
                }

                if let statusLine = content.statusLine, !statusLine.isEmpty {
                    Text(statusLine)
                        .font(style.font(style.statusSize, .regular))
                        .foregroundStyle(style.mutedColor)
                        .lineLimit(2)
                        .padding(.top, style.segmentSpacing * 0.5)
                }

                Spacer(minLength: 0)

                if content.footerURL != nil || content.wordmark != nil {
                    ShareCardFooter(
                        url: content.footerURL,
                        wordmark: nil,
                        style: style,
                        alignment: .leading
                    )
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            VStack(alignment: .trailing, spacing: style.segmentSpacing) {
                if let wordmark = content.wordmark, !wordmark.isEmpty {
                    ShareCardSignature(wordmark: wordmark, size: style.titleSize * 0.45, style: style)
                }

                Spacer(minLength: 0)

                if !content.breakdownSegments.isEmpty {
                    ShareCardBreakdownBar(
                        segments: content.breakdownSegments,
                        height: style.breakdownBarHeight,
                        cornerRadius: style.breakdownBarHeight * 0.35,
                        backgroundDivider: style.divider
                    )

                    VStack(alignment: .trailing, spacing: 2) {
                        ForEach(content.breakdownSegments) { segment in
                            HStack(spacing: style.segmentSpacing * 0.4) {
                                Text("\(segment.count)")
                                    .font(style.font(style.subtitleSize * 0.85, .semibold))
                                    .monospacedDigit()
                                    .foregroundStyle(style.titleColor)
                                Text(segment.label)
                                    .font(style.font(style.subtitleSize * 0.85, .bold))
                                    .foregroundStyle(segment.color)
                            }
                        }
                    }
                }
            }
            .frame(width: 240 + style.outerPadding * 1.5)
        }
        .padding(style.outerPadding)
    }
}

#endif // !os(Android)
