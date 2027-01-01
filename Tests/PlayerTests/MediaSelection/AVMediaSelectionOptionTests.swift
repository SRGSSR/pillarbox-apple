//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import AVFoundation
import Testing

struct AVMediaSelectionOptionTests {
    @Test
    func sortedOptions() {
        let option1 = AVMediaSelectionOptionMock(displayName: "English")
        let option2 = AVMediaSelectionOptionMock(displayName: "French")
        #expect(option1 < option2)
    }

    @Test
    func sortedOptionsWithSameName() {
        let option1 = AVMediaSelectionOptionMock(displayName: "English")
        let option2 = AVMediaSelectionOptionMock(displayName: "English")
        #expect(!(option1 < option2))
        #expect(!(option2 < option1))
    }

    @Test
    func sortedOptionsWithOriginal() {
        let option1 = AVMediaSelectionOptionMock(displayName: "English")
        let option2 = AVMediaSelectionOptionMock(displayName: "French", characteristics: [.isOriginalContent])
        #expect(option2 < option1)
    }
}
