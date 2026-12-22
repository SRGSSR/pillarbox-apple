//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxCore

import Combine
import PillarboxExpectations
import Testing

struct WithPreviousPublisherTests {
    @Test
    func empty() async {
        await expectNothingPublished(from: Empty<Int, Never>().withPrevious(), during: .seconds(1))
    }

    @Test
    func previousValues() async {
        await expectAtLeastEqualPublished(
            values: [nil, 1, 2, 3, 4],
            from: (1...5).publisher.withPrevious().map(\.previous)
        )
    }

    @Test
    func currentValues() async {
        await expectAtLeastEqualPublished(
            values: [1, 2, 3, 4, 5],
            from: (1...5).publisher.withPrevious().map(\.current)
        )
    }

    @Test
    func optionalPreviousValues() async {
        await expectAtLeastEqualPublished(
            values: [-1, 1, 2, 3, 4],
            from: (1...5).publisher.withPrevious(-1).map(\.previous)
        )
    }

    @Test
    func optionalCurrentValues() async {
        await expectAtLeastEqualPublished(
            values: [1, 2, 3, 4, 5],
            from: (1...5).publisher.withPrevious(-1).map(\.current)
        )
    }
}
