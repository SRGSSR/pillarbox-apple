//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import AVFoundation
import Testing

struct AVMediaSelectionGroupTests {
    @Test
    func preferredMediaSelectionOptionsWithCharacteristics() {
        let options: [AVMediaSelectionOptionMock] = [
            .init(displayName: "Option 1 (music)", languageCode: "fr", characteristics: [.describesMusicAndSoundForAccessibility]),
            .init(displayName: "Option 2", languageCode: "fr", characteristics: []),
            .init(displayName: "Option 3 (music)", languageCode: "en", characteristics: [.describesMusicAndSoundForAccessibility]),
            .init(displayName: "Option 4", languageCode: "it", characteristics: []),
        ]

        let displayNames = AVMediaSelectionGroup.preferredMediaSelectionOptions(
            from: options,
            withMediaCharacteristics: [.describesMusicAndSoundForAccessibility]
        )
        .map(\.displayName)
        .sorted()
        #expect(displayNames == [
            "Option 1 (music)",
            "Option 3 (music)",
            "Option 4",
        ])
    }

    @Test
    func preferredMediaSelectionOptionsWithoutCharacteristics() {
        let options: [AVMediaSelectionOptionMock] = [
            .init(displayName: "Option 1 (music)", languageCode: "fr", characteristics: [.describesMusicAndSoundForAccessibility]),
            .init(displayName: "Option 2", languageCode: "fr", characteristics: []),
            .init(displayName: "Option 3 (music)", languageCode: "en", characteristics: [.describesMusicAndSoundForAccessibility]),
            .init(displayName: "Option 4", languageCode: "it", characteristics: []),
        ]

        let displayNames = AVMediaSelectionGroup.preferredMediaSelectionOptions(
            from: options,
            withoutMediaCharacteristics: [.describesMusicAndSoundForAccessibility]
        )
        .map(\.displayName)
        .sorted()
        #expect(displayNames == [
            "Option 2",
            "Option 3 (music)",
            "Option 4",
        ])
    }
}
