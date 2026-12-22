//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxCore

import Combine
import PillarboxExpectations
import Testing

struct WaitPublisherTests {
    @Test
    func wait() async {
        let signal = PassthroughSubject<Void, Never>()

        let publisher = Just("Received")
            .wait(untilOutputFrom: signal)
        await expectNothingPublished(from: publisher, during: .milliseconds(100))

        await expectAtLeastEqualPublished(values: ["Received"], from: publisher) {
            signal.send(())
        }
    }
}
