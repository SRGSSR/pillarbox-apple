//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxCore

import Combine
import PillarboxExpectations
import Testing

struct PublishAndRepeatOnOutputFromTests {
    private let trigger = Trigger()

    @Test
    func noSignal() async {
        let publisher = Publishers.PublishAndRepeat(onOutputFrom: Optional<AnyPublisher<Void, Never>>.none) {
            Just("out")
        }
        await expectAtLeastEqualPublished(values: ["out"], from: publisher)
    }

    @Test
    func inactiveSignal() async {
        let publisher = Publishers.PublishAndRepeat(onOutputFrom: trigger.signal(activatedBy: 1)) {
            Just("out")
        }
        await expectAtLeastEqualPublished(values: ["out"], from: publisher)
    }

    @Test
    func activeSignal() async {
        let publisher = Publishers.PublishAndRepeat(onOutputFrom: trigger.signal(activatedBy: 1)) {
            Just("out")
        }
        await expectAtLeastEqualPublished(values: ["out", "out"], from: publisher) { [trigger] in
            trigger.activate(for: 1)
        }
    }
}
