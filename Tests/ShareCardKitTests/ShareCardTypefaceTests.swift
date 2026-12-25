//
//  ShareCardTypefaceTests.swift
//
//  Copyright © 2026 ShareCardKit. All rights reserved.
//

import Testing
@testable import ShareCardKit

@Suite("ShareCardTypeface + render option defaults")
struct ShareCardTypefaceTests {

    private let typeface = ShareCardTypeface(
        text: [.regular: "Text-Regular", .semibold: "Text-SemiBold", .heavy: "Text-Heavy"],
        display: [.heavy: "Display-Heavy"]
    )

    @Test("A text run takes the text cut's face at its weight")
    func textRunTakesTextCut() {
        #expect(typeface.fontName(for: .regular) == "Text-Regular")
        #expect(typeface.fontName(for: .semibold) == "Text-SemiBold")
        #expect(typeface.fontName(for: .heavy) == "Text-Heavy")
    }

    @Test("A display run takes the display cut's face when the typeface names one")
    func displayRunTakesDisplayCut() {
        #expect(typeface.fontName(for: .heavy, display: true) == "Display-Heavy")
    }

    @Test("A display weight the typeface leaves out falls back to the text cut at that weight")
    func displayFallsBackToTextCut() {
        #expect(typeface.fontName(for: .semibold, display: true) == "Text-SemiBold")
    }

    @Test("A weight neither cut names resolves to nil, which sets the system font")
    func missingWeightIsSystem() {
        #expect(typeface.fontName(for: .medium) == nil)
        #expect(typeface.fontName(for: .bold, display: true) == nil)
    }

    @Test("Weights carry their CSS numbers, as the server renderer names them")
    func weightNumbers() {
        #expect(ShareCardTypeface.Weight.allCases.map(\.rawValue) == [400, 500, 600, 700, 800])
    }

    @Test("Default options draw the dark card, as PNG, in the system font")
    func defaultOptions() {
        let options = ShareCardRenderOptions()
        #expect(options.appearance == .dark)
        #expect(options.format == .png)
        #expect(options.typeface == nil)
    }

    @Test("Options carry the host's typeface and compare by it")
    func optionsCarryTypeface() {
        let options = ShareCardRenderOptions(typeface: typeface)
        #expect(options.typeface == typeface)
        #expect(options != ShareCardRenderOptions())
    }
}
