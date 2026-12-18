//
//  ShareCardTypeface.swift
//
//  Copyright © 2026 ShareCardKit. All rights reserved.
//

// Foundation only: a typeface is a set of PostScript names, portable on every
// platform (the Android successor renders on the server and ignores it).
import Foundation

// MARK: - ShareCardTypeface

/// The faces a card sets its text in, by PostScript name, supplied by the host app.
///
/// The kit bundles no font. A host that wants its own type on the cards registers
/// the faces with the system (`CTFontManagerRegisterFontsForURL`, as it does for
/// its own UI) and passes their names here through `ShareCardRenderOptions`. With
/// no typeface, or for a weight the typeface leaves out, a run falls back to the
/// system font at that weight.
///
/// Two cuts: `text` sets every run but the title and the wordmark, and `display`
/// sets those two (the title and the signature's word, both at `.heavy`). A
/// display weight the typeface leaves out falls back to the text cut's face at
/// that weight, then to the system font.
///
/// ```swift
/// ShareCardTypeface(
///     text: [.regular: "InterAyes-Regular", .medium: "InterAyes-Medium",
///            .semibold: "InterAyes-SemiBold", .bold: "InterAyes-Bold"],
///     display: [.heavy: "InterDisplayAyes-ExtraBold"]
/// )
/// ```
public struct ShareCardTypeface: Sendable, Equatable {

    /// The weights the built-in layouts set, by their CSS number.
    public enum Weight: Int, Sendable, CaseIterable {
        case regular = 400
        case medium = 500
        case semibold = 600
        case bold = 700
        case heavy = 800
    }

    /// PostScript names of the text cut, by weight.
    public var text: [Weight: String]

    /// PostScript names of the display cut, by weight.
    public var display: [Weight: String]

    public init(text: [Weight: String], display: [Weight: String] = [:]) {
        self.text = text
        self.display = display
    }

    /// The face a run at `weight` is set in, or `nil` for the system font.
    public func fontName(for weight: Weight, display isDisplay: Bool = false) -> String? {
        if isDisplay, let name = display[weight] { return name }
        return text[weight]
    }
}
