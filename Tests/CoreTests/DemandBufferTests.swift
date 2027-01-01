//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxCore

import Combine
import Foundation
import Testing

struct DemandBufferTests {
    @Test
    func emptyBuffer() {
        let buffer = DemandBuffer<Int>()
        #expect(buffer.values.isEmpty)
        #expect(buffer.requested == .none)
    }

    @Test
    func prefilledBuffer() {
        let buffer: DemandBuffer = [1, 2]
        #expect(buffer.values == [1, 2])
    }

    @Test
    func limitedRequestWithEmptyBuffer() {
        let buffer = DemandBuffer<Int>()
        #expect(buffer.request(.max(2)).isEmpty)
        #expect(buffer.requested == .max(2))
    }

    @Test
    func limitedRequestWithPartiallyFilledBuffer() {
        let buffer: DemandBuffer = [1, 2]
        #expect(buffer.request(.max(10)) == [1, 2])
        #expect(buffer.requested == .max(8))
    }

    @Test
    func limitedRequestWithFullyFilledBuffer() {
        let buffer: DemandBuffer = [1, 2, 3, 4]
        #expect(buffer.request(.max(2)) == [1, 2])
        #expect(buffer.requested == .max(0))
        #expect(buffer.append(5).isEmpty)
    }

    @Test
    func unlimitedRequestWithEmptyBuffer() {
        let buffer = DemandBuffer<Int>()
        #expect(buffer.request(.unlimited).isEmpty)
        #expect(buffer.requested == .unlimited)
    }

    @Test
    func unlimitedRequestWithFilledBuffer() {
        let buffer: DemandBuffer = [1, 2]
        #expect(buffer.request(.unlimited) == [1, 2])
        #expect(buffer.requested == .unlimited)
    }

    @Test
    func appendWithPendingLimitedRequest() {
        let buffer = DemandBuffer<Int>()
        #expect(buffer.request(.max(2)).isEmpty)
        #expect(buffer.append(1) == [1])
        #expect(buffer.append(2) == [2])
        #expect(buffer.requested == .max(0))
        #expect(buffer.append(3).isEmpty)
    }

    @Test
    func appendWithPendingUnlimitedRequest() {
        let buffer = DemandBuffer<Int>()
        #expect(buffer.request(.unlimited).isEmpty)
        #expect(buffer.append(1) == [1])
        #expect(buffer.append(2) == [2])
    }

    @Test
    func threadSafety() {
        let buffer = DemandBuffer<Int>()
        for i in 0..<1000 {
            DispatchQueue.global().async {
                _ = buffer.append(i)
            }
            DispatchQueue.global().async {
                _ = buffer.request(.unlimited)
            }
        }
    }
}
