//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxCore

import PillarboxExpectations
import Testing

struct RangeReplaceableCollectionTests {
    @Test
    func moveForward() {
        var array = [1, 2, 3, 4, 5, 6, 7]
        array.move(from: 2, to: 5)
        #expect(array == [1, 2, 4, 5, 3, 6, 7])
    }

    @Test
    func moveBackward() {
        var array = [1, 2, 3, 4, 5, 6, 7]
        array.move(from: 5, to: 2)
        #expect(array == [1, 2, 6, 3, 4, 5, 7])
    }

    @Test
    func moveToEnd() {
        var array = [1, 2, 3, 4, 5, 6, 7]
        array.move(from: 2, to: 7)
        #expect(array == [1, 2, 4, 5, 6, 7, 3])
    }

    @Test
    func moveSameItem() {
        var array = [1, 2, 3, 4, 5, 6, 7]
        array.move(from: 2, to: 2)
        #expect(array == [1, 2, 3, 4, 5, 6, 7])
    }

    @Test(.requiresCrashSupport)
    func moveFromNegativeIndex() {
        var array = [1, 2, 3, 4, 5, 6, 7]
        expectCrash { array.move(from: -1, to: 2) }
    }

    @Test(.requiresCrashSupport)
    func moveFromIndexAfterEnd() {
        var array = [1, 2, 3, 4, 5, 6, 7]
        expectCrash { array.move(from: 8, to: 2) }
    }

    @Test(.requiresCrashSupport)
    func moveToNegativeIndex() {
        var array = [1, 2, 3, 4, 5, 6, 7]
        expectCrash { array.move(from: 2, to: -1) }
    }

    @Test(.requiresCrashSupport)
    func moveToIndexAfterEnd() {
        var array = [1, 2, 3, 4, 5, 6, 7]
        expectCrash { array.move(from: 2, to: 8) }
    }
}
