//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import CoreMedia
import Testing

struct StreamTypeTests {
    @Test
    func allCases() {
        #expect(StreamType(for: .zero, duration: .invalid) == .unknown)
        #expect(StreamType(for: .zero, duration: .indefinite) == .live)
        #expect(StreamType(for: .finite, duration: .indefinite) == .dvr)
        #expect(StreamType(for: .zero, duration: .zero) == .onDemand)
    }
}

private extension CMTimeRange {
    static let finite = Self(start: .zero, duration: .init(value: 1, timescale: 1))
}
