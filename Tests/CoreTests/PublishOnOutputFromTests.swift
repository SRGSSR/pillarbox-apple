//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxCore

import Combine
import PillarboxExpectations
import Testing

struct PublishOnOutputFromTests {
    private let trigger = Trigger()

    @Test
    func noSignal() async {
        let publisher = Publishers.Publish(onOutputFrom: Optional<AnyPublisher<Void, Never>>.none) {
            Just("out")
        }
        await expectNothingPublished(from: publisher, during: .seconds(1))
    }

    @Test
    func inactiveSignal() async {
        let publisher = Publishers.Publish(onOutputFrom: trigger.signal(activatedBy: 1)) {
            Just("out")
        }
        await expectNothingPublished(from: publisher, during: .seconds(1))
    }

    @Test
    func activeSignal() async {
        let publisher = Publishers.Publish(onOutputFrom: trigger.signal(activatedBy: 1)) {
            Just("out")
        }
        await expectAtLeastEqualPublished(values: ["out"], from: publisher) { [trigger] in
            trigger.activate(for: 1)
        }
    }
}
