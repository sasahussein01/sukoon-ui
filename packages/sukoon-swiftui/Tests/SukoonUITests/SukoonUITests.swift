// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import SwiftUI
import XCTest
@testable import SukoonUI

final class SukoonUITests: XCTestCase {
    func testTenPresets() {
        XCTAssertEqual(SukoonPreset.allCases.count, 10)
    }

    func testFlagshipLightMatchesFlutter() {
        let palette = SukoonPreset.sukoon.lightPalette
        XCTAssertEqual(palette.surface, Color(hex: 0xF6F3EC))
        XCTAssertEqual(palette.onSurface, Color(hex: 0x15211C))
        XCTAssertEqual(palette.primary, Color(hex: 0x0B6552))
        XCTAssertEqual(palette.primaryContainer, Color(hex: 0xC9EAD9))
        XCTAssertEqual(palette.tertiary, Color(hex: 0xB57E24))
    }

    func testOnyxDarkPrimaryIsSeed() {
        XCTAssertEqual(SukoonPreset.onyxOlive.darkPalette.primary, Color(hex: 0x7FE3C0))
        XCTAssertEqual(SukoonPreset.onyxOlive.accent, Color(hex: 0xD9B36A))
    }

    func testPetalSeedCornerMirrorsInRTL() {
        let rect = CGRect(x: 0, y: 0, width: 200, height: 100)
        let ltr = PetalShape(layoutDirection: .leftToRight).path(in: rect)
        let rtl = PetalShape(layoutDirection: .rightToLeft).path(in: rect)
        XCTAssertFalse(ltr.isEmpty)
        XCTAssertNotEqual(ltr.boundingRect, .zero)
        // Mirrored petal is a different path but the same bounds.
        XCTAssertEqual(ltr.boundingRect, rtl.boundingRect)
        XCTAssertNotEqual(
            PetalShape(layoutDirection: .leftToRight),
            PetalShape(layoutDirection: .rightToLeft)
        )
    }

    func testThemeResolvesPalette() {
        let theme = SukoonTheme(preset: .ocean, colorScheme: .dark)
        XCTAssertTrue(theme.isDark)
        XCTAssertEqual(theme.palette, SukoonPreset.ocean.darkPalette)
    }
}
