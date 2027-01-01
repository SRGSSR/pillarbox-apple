//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxCore

import Combine
import Foundation
import PillarboxExpectations
import Testing

struct AccumulatePublisherTests {
    private static func publisher(at index: Int) -> AnyPublisher<Int, Never> {
        precondition(index > 0)
        return Just(index)
            .delay(for: .seconds(Double(index) * 0.1), scheduler: DispatchQueue.main)
            .eraseToAnyPublisher()
    }

    private static func prependedPublisher(at index: Int) -> AnyPublisher<Int, Never> {
        precondition(index > 0)
        return Just(index)
            .delay(for: .seconds(Double(index) * 0.1), scheduler: DispatchQueue.main)
            .prepend(0)
            .eraseToAnyPublisher()
    }

    @Test
    func syntaxWithoutTypeErasure() async {
        await expectOnlyEqualPublished(
            values: [
                [1, 2, 3]
            ],
            from: Publishers.AccumulateLatestMany(
                Just(1),
                Just(2),
                Just(3)
            )
        )
    }

    @Test
    func accumulateOne() async {
        await expectOnlyEqualPublished(
            values: [
                [1]
            ],
            from: Publishers.AccumulateLatestMany(
                Self.publisher(at: 1)
            )
        )
    }

    @Test
    func accumulateTwo() async {
        await expectOnlyEqualPublished(
            values: [
                [1, 2]
            ],
            from: Publishers.AccumulateLatestMany(
                Self.publisher(at: 1),
                Self.publisher(at: 2)
            )
        )
    }

    @Test
    func accumulateThree() async {
        await expectOnlyEqualPublished(
            values: [
                [1, 2, 3]
            ],
            from: Publishers.AccumulateLatestMany(
                Self.publisher(at: 1),
                Self.publisher(at: 2),
                Self.publisher(at: 3)
            )
        )
    }

    @Test
    func accumulateFour() async {
        await expectOnlyEqualPublished(
            values: [
                [1, 2, 3, 4]
            ],
            from: Publishers.AccumulateLatestMany(
                Self.publisher(at: 1),
                Self.publisher(at: 2),
                Self.publisher(at: 3),
                Self.publisher(at: 4)
            )
        )
    }

    @Test
    func accumulateFive() async {
        await expectOnlyEqualPublished(
            values: [
                [1, 2, 3, 4, 5]
            ],
            from: Publishers.AccumulateLatestMany(
                Self.publisher(at: 1),
                Self.publisher(at: 2),
                Self.publisher(at: 3),
                Self.publisher(at: 4),
                Self.publisher(at: 5)
            )
        )
    }

    @Test
    func accumulateOnePrepended() async {
        await expectOnlyEqualPublished(
            values: [
                [0],
                [1],
            ],
            from: Publishers.AccumulateLatestMany(
                Self.prependedPublisher(at: 1)
            )
        )
    }

    @Test
    func accumulateTwoPrepended() async {
        await expectOnlyEqualPublished(
            values: [
                [0, 0],
                [1, 0],
                [1, 2],
            ],
            from: Publishers.AccumulateLatestMany(
                Self.prependedPublisher(at: 1),
                Self.prependedPublisher(at: 2)
            )
        )
    }

    @Test
    func accumulateThreePrepended() async {
        await expectOnlyEqualPublished(
            values: [
                [0, 0, 0],
                [1, 0, 0],
                [1, 2, 0],
                [1, 2, 3],
            ],
            from: Publishers.AccumulateLatestMany(
                Self.prependedPublisher(at: 1),
                Self.prependedPublisher(at: 2),
                Self.prependedPublisher(at: 3)
            )
        )
    }

    @Test
    func accumulateFourPrepended() async {
        await expectOnlyEqualPublished(
            values: [
                [0, 0, 0, 0],
                [1, 0, 0, 0],
                [1, 2, 0, 0],
                [1, 2, 3, 0],
                [1, 2, 3, 4],
            ],
            from: Publishers.AccumulateLatestMany(
                Self.prependedPublisher(at: 1),
                Self.prependedPublisher(at: 2),
                Self.prependedPublisher(at: 3),
                Self.prependedPublisher(at: 4)
            )
        )
    }

    @Test
    func accumulateFivePrepended() async {
        await expectOnlyEqualPublished(
            values: [
                [0, 0, 0, 0, 0],
                [1, 0, 0, 0, 0],
                [1, 2, 0, 0, 0],
                [1, 2, 3, 0, 0],
                [1, 2, 3, 4, 0],
                [1, 2, 3, 4, 5],
            ],
            from: Publishers.AccumulateLatestMany(
                Self.prependedPublisher(at: 1),
                Self.prependedPublisher(at: 2),
                Self.prependedPublisher(at: 3),
                Self.prependedPublisher(at: 4),
                Self.prependedPublisher(at: 5)
            )
        )
    }
}
