//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxCore

import Testing

struct CollectionTests {
    @Test
    func removeDuplicates() {
        #expect([1, 2, 3, 4].removeDuplicates() == [1, 2, 3, 4])
        #expect([1, 2, 1, 4].removeDuplicates() == [1, 2, 4])
    }

    @Test
    func safeIndex() {
        #expect([1, 2, 3][safeIndex: 0] == 1)
        #expect([1, 2, 3][safeIndex: -1] == nil)
        #expect([1, 2, 3][safeIndex: 3] == nil)
    }
}
