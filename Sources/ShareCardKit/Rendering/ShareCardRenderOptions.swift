//
//  ShareCardRenderOptions.swift
//
//  Copyright © 2026 ShareCardKit. All rights reserved.
//

// Foundation, not CoreGraphics: CG geometry values (CGFloat) come through
// Foundation on every platform, including Android/corelibs where no CoreGraphics
// module exists.
import Foundation

// MARK: - ShareCardRenderOptions

/// Renderer-wide knobs. Defaults are tuned for social feeds:
/// dark appearance (the card reads as a standalone object in a feed, and the
/// host app's identity leads with dark), PNG output (sharper for text-heavy
/// cards; no JPEG ringing) and the system font until the host supplies its own.
public struct ShareCardRenderOptions: Sendable, Equatable {

    public enum Appearance: Sendable, Equatable {
        case light
        case dark
    }

    public enum Format: Sendable, Equatable {

        /// Lossless. Default. Best for text + flat color regions.
        case png

        /// Lossy. Use when payload size matters more than crispness;
        /// `quality` is clamped to `0...1` at encode time.
        case jpeg(quality: CGFloat)
    }

    public var appearance: Appearance
    public var format: Format

    /// The faces the built-in layouts set their text in; `nil` sets the system font.
    /// Views passed to `render(_:size:)` own their own type and ignore it.
    public var typeface: ShareCardTypeface?

    public init(
        appearance: Appearance = .dark,
        format: Format = .png,
        typeface: ShareCardTypeface? = nil
    ) {
        self.appearance = appearance
        self.format = format
        self.typeface = typeface
    }
}
