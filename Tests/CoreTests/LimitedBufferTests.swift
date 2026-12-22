//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxCore

import Foundation
import Testing

struct LimitedBufferTests {
    @Test
    func bufferWithZeroSize() {
        let buffer = LimitedBuffer<Int>(size: 0)
        #expect(buffer.values.isEmpty)
        buffer.append(1)
        #expect(buffer.values.isEmpty)
    }

    @Test
    func bufferWithFiniteSize() {
        let buffer = LimitedBuffer<Int>(size: 2)
        #expect(buffer.values.isEmpty)
        buffer.append(1)
        #expect(buffer.values == [1])
        buffer.append(2)
        #expect(buffer.values == [1, 2])
        buffer.append(3)
        #expect(buffer.values == [2, 3])
    }

    @Test
    func threadSafety() {
        let buffer = LimitedBuffer<Int>(size: 100)
        for i in 0..<10000 {
            DispatchQueue.global().async {
                buffer.append(i)
            }
            DispatchQueue.global().async {
                _ = buffer.values
            }
        }
    }
}
