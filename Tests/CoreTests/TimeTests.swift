//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxCore

import CoreMedia
import Testing

struct TimeTests {
    @Test
    func closeWithFiniteTimes() {
        #expect(CMTime.close(within: 0)(CMTime.zero, .zero))
        #expect(CMTime.close(within: 0.5)(CMTime.zero, .zero))

        #expect(CMTime.close(within: 0.5)(CMTime(value: 2, timescale: 1), CMTime(value: 2, timescale: 1)))
        #expect(CMTime.close(within: 0.5)(CMTime(value: 2, timescale: 1), CMTime(value: 200, timescale: 100)))
        #expect(CMTime.close(within: 0.5)(CMTime.zero, CMTime(value: 1, timescale: 2)))
        #expect(!CMTime.close(within: 0.5)(CMTime.zero, CMTime(value: 2, timescale: 1)))

        #expect(!CMTime.close(within: 0)(CMTime.zero, CMTime(value: 1, timescale: 10000)))
    }

    @Test
    func closeWithPositiveInfiniteValues() {
        #expect(CMTime.close(within: 0)(CMTime.positiveInfinity, .positiveInfinity))
        #expect(CMTime.close(within: 0.5)(CMTime.positiveInfinity, .positiveInfinity))

        #expect(!CMTime.close(within: 10000)(CMTime.positiveInfinity, .zero))
        #expect(!CMTime.close(within: 10000)(CMTime.positiveInfinity, .negativeInfinity))
        #expect(!CMTime.close(within: 10000)(CMTime.positiveInfinity, .indefinite))
        #expect(!CMTime.close(within: 10000)(CMTime.positiveInfinity, .invalid))
    }

    @Test
    func closeWithMinusInfiniteValues() {
        #expect(CMTime.close(within: 0)(CMTime.negativeInfinity, .negativeInfinity))
        #expect(CMTime.close(within: 0.5)(CMTime.negativeInfinity, .negativeInfinity))

        #expect(!CMTime.close(within: 10000)(CMTime.negativeInfinity, .zero))
        #expect(!CMTime.close(within: 10000)(CMTime.negativeInfinity, .positiveInfinity))
        #expect(!CMTime.close(within: 10000)(CMTime.negativeInfinity, .indefinite))
        #expect(!CMTime.close(within: 10000)(CMTime.negativeInfinity, .invalid))
    }

    @Test
    func closeWithIndefiniteValues() {
        #expect(CMTime.close(within: 0)(CMTime.indefinite, .indefinite))
        #expect(CMTime.close(within: 0.5)(CMTime.indefinite, .indefinite))

        #expect(!CMTime.close(within: 10000)(CMTime.indefinite, .zero))
        #expect(!CMTime.close(within: 10000)(CMTime.indefinite, .positiveInfinity))
        #expect(!CMTime.close(within: 10000)(CMTime.indefinite, .negativeInfinity))
        #expect(!CMTime.close(within: 10000)(CMTime.indefinite, .invalid))
    }

    @Test
    func closeWithInvalidValues() {
        #expect(CMTime.close(within: 0)(CMTime.invalid, .invalid))
        #expect(CMTime.close(within: 0.5)(CMTime.invalid, .invalid))

        #expect(!CMTime.close(within: 10000)(CMTime.invalid, .zero))
        #expect(!CMTime.close(within: 10000)(CMTime.invalid, .positiveInfinity))
        #expect(!CMTime.close(within: 10000)(CMTime.invalid, .negativeInfinity))
        #expect(!CMTime.close(within: 10000)(CMTime.invalid, .indefinite))
    }

    @Test
    func timeRangeIsValidAndNotEmpty() {
        #expect(!CMTimeRange.invalid.isValidAndNotEmpty)
        #expect(!CMTimeRange.zero.isValidAndNotEmpty)
        #expect(!CMTimeRange(
            start: CMTime(value: 1, timescale: 1),
            end: CMTime(value: 1, timescale: 1)
        ).isValidAndNotEmpty)
        #expect(CMTimeRange(
            start: CMTime(value: 0, timescale: 1),
            end: CMTime(value: 1, timescale: 1)
        ).isValidAndNotEmpty)
    }
}
