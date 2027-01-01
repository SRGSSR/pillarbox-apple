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

struct ClockIntervalPublisherTests {
    @Test
    func measureSingleEvent() async {
        let publisher = Just(1)
            .delay(for: .milliseconds(500), scheduler: DispatchQueue.main)
            .measureInterval()
            .map { $0.timeInterval() }
        await expectAtLeastPublished(values: [0.5], from: publisher, to: beClose(within: 0.1))
    }

    @Test
    func measureMultipleEvents() async {
        let publisher = [1, 2].publisher
            .delay(for: .milliseconds(500), scheduler: DispatchQueue.main)
            .measureInterval()
            .map { $0.timeInterval() }
        await expectAtLeastPublished(values: [0.5, 0], from: publisher, to: beClose(within: 0.1))
    }

    @Test
    func measureNoEvents() async {
        let publisher = Empty<Int, Never>()
            .delay(for: .milliseconds(500), scheduler: DispatchQueue.main)
            .measureInterval()
            .map { $0.timeInterval() }
        await expectNothingPublished(from: publisher, during: .seconds(1))
    }

    @Test
    func withSingleEvent() async {
        let publisher = Just(1)
            .delay(for: .milliseconds(500), scheduler: DispatchQueue.main)
            .withInterval()
            .map { $1.timeInterval() }
        await expectAtLeastPublished(values: [0.5], from: publisher, to: beClose(within: 0.1))
    }

    @Test
    func withMultipleEvents() async {
        let publisher = [1, 2].publisher
            .delay(for: .milliseconds(500), scheduler: DispatchQueue.main)
            .withInterval()
            .map { $1.timeInterval() }
        await expectAtLeastPublished(values: [0.5, 0], from: publisher, to: beClose(within: 0.1))
    }

    @Test
    func withNoEvents() async {
        let publisher = Empty<Int, Never>()
            .delay(for: .milliseconds(500), scheduler: DispatchQueue.main)
            .withInterval()
            .map { $1.timeInterval() }
        await expectNothingPublished(from: publisher, during: .seconds(1))
    }
}
