//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import CoreMedia
import Testing

struct CMTimeTests {
    @Test
    func clampedWithNonEmptyRange() {
        let range = CMTimeRange(start: CMTime(value: 1, timescale: 1), end: CMTime(value: 10, timescale: 1))
        #expect(CMTime.zero.clamped(to: range) == CMTime(value: 1, timescale: 1))
        #expect(CMTime.invalid.clamped(to: range) == .invalid)
        #expect(CMTime(value: 1, timescale: 1).clamped(to: range) == CMTime(value: 1, timescale: 1))
        #expect(CMTime(value: 5, timescale: 1).clamped(to: range) == CMTime(value: 5, timescale: 1))
        #expect(CMTime(value: 10, timescale: 1).clamped(to: range) == CMTime(value: 10, timescale: 1))
        #expect(CMTime(value: 20, timescale: 1).clamped(to: range) == CMTime(value: 10, timescale: 1))
    }

    @Test
    func clampedWithNonEmptyRangeAndOffset() {
        let range = CMTimeRange(start: CMTime(value: 1, timescale: 1), end: CMTime(value: 10, timescale: 1))
        let offset = CMTime(value: 1, timescale: 10)
        #expect(CMTime.zero.clamped(to: range, offset: offset) == CMTime(value: 1, timescale: 1))
        #expect(CMTime.invalid.clamped(to: range, offset: offset) == .invalid)
        #expect(CMTime(value: 1, timescale: 1).clamped(to: range, offset: offset) == CMTime(value: 1, timescale: 1))
        #expect(CMTime(value: 5, timescale: 1).clamped(to: range, offset: offset) == CMTime(value: 5, timescale: 1))
        #expect(CMTime(value: 10, timescale: 1).clamped(to: range, offset: offset) == CMTime(value: 99, timescale: 10))
        #expect(CMTime(value: 20, timescale: 1).clamped(to: range, offset: offset) == CMTime(value: 99, timescale: 10))
    }

    @Test
    func clampedWithNonEmptyRangeAndLargeOffset() {
        let range = CMTimeRange(start: CMTime(value: 1, timescale: 1), end: CMTime(value: 10, timescale: 1))
        let offset = CMTime(value: 100, timescale: 1)
        #expect(CMTime.zero.clamped(to: range, offset: offset) == CMTime(value: 1, timescale: 1))
        #expect(CMTime.invalid.clamped(to: range, offset: offset) == .invalid)
        #expect(CMTime(value: 1, timescale: 1).clamped(to: range, offset: offset) == CMTime(value: 1, timescale: 1))
        #expect(CMTime(value: 5, timescale: 1).clamped(to: range, offset: offset) == CMTime(value: 1, timescale: 1))
        #expect(CMTime(value: 10, timescale: 1).clamped(to: range, offset: offset) == CMTime(value: 1, timescale: 1))
        #expect(CMTime(value: 20, timescale: 1).clamped(to: range, offset: offset) == CMTime(value: 1, timescale: 1))
    }

    @Test
    func clampedWithEmptyRange() {
        let range = CMTimeRange(start: CMTime(value: 1, timescale: 1), end: CMTime(value: 1, timescale: 1))
        #expect(CMTime.zero.clamped(to: range) == CMTime(value: 1, timescale: 1))
        #expect(CMTime.invalid.clamped(to: range) == .invalid)
        #expect(CMTime(value: 1, timescale: 1).clamped(to: range) == CMTime(value: 1, timescale: 1))
        #expect(CMTime(value: 5, timescale: 1).clamped(to: range) == CMTime(value: 1, timescale: 1))
    }

    @Test
    func clampedWithEmptyRangeAndOffset() {
        let range = CMTimeRange(start: CMTime(value: 1, timescale: 1), end: CMTime(value: 1, timescale: 1))
        let offset = CMTime(value: 1, timescale: 10)
        #expect(CMTime.zero.clamped(to: range, offset: offset) == CMTime(value: 1, timescale: 1))
        #expect(CMTime.invalid.clamped(to: range, offset: offset) == .invalid)
        #expect(CMTime(value: 1, timescale: 1).clamped(to: range, offset: offset) == CMTime(value: 1, timescale: 1))
        #expect(CMTime(value: 5, timescale: 1).clamped(to: range, offset: offset) == CMTime(value: 1, timescale: 1))
    }

    @Test
    func clampedWithInvalidRange() {
        let range = CMTimeRange.invalid
        #expect(CMTime.zero.clamped(to: range) == .invalid)
        #expect(CMTime.invalid.clamped(to: range) == .invalid)
        #expect(CMTime(value: 1, timescale: 1).clamped(to: range) == .invalid)
    }

    @Test
    func clampedWithInvalidRangeAndOffset() {
        let range = CMTimeRange.invalid
        let offset = CMTime(value: 1, timescale: 10)
        #expect(CMTime.zero.clamped(to: range, offset: offset) == .invalid)
        #expect(CMTime.invalid.clamped(to: range, offset: offset) == .invalid)
        #expect(CMTime(value: 1, timescale: 1).clamped(to: range, offset: offset) == .invalid)
    }

    @Test
    func afterWithoutTimeRange() {
        let time = CMTime(value: 5, timescale: 1)
        #expect(time.after(timeRanges: []) == nil)
    }

    @Test
    func afterWithMatchingTimeRange() {
        let time = CMTime(value: 5, timescale: 1)
        #expect(time.after(timeRanges: [
            .init(start: CMTime(value: 2, timescale: 1), end: CMTime(value: 6, timescale: 1))
        ]) == CMTime(value: 6, timescale: 1))
    }

    @Test
    func afterWithoutMatchingTimeRange() {
        let time = CMTime(value: 5, timescale: 1)
        #expect(time.after(timeRanges: [
            .init(start: CMTime(value: 12, timescale: 1), end: CMTime(value: 16, timescale: 1))
        ]) == nil)
    }

    @Test
    func afterWithMatchingTimeRanges() {
        let time = CMTime(value: 5, timescale: 1)
        #expect(time.after(timeRanges: [
            .init(start: CMTime(value: 2, timescale: 1), end: CMTime(value: 6, timescale: 1)),
            .init(start: CMTime(value: 4, timescale: 1), end: CMTime(value: 10, timescale: 1)),
        ]) == CMTime(value: 10, timescale: 1))
    }
}
