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

struct TriggerTests {
    @Test
    func inactive() async {
        let trigger = Trigger()
        await expectNothingPublished(from: trigger.signal(activatedBy: 1), during: .seconds(1))
    }

    @Test
    func activeWithSignal() async {
        let trigger = Trigger()
        await expectAtLeastEqualPublished(values: ["out"], from: trigger.signal(activatedBy: 1).map { _ in "out" }) {
            trigger.activate(for: 1)
        }
    }

    @Test
    func multipleActivations() async {
        let trigger = Trigger()
        await expectAtLeastEqualPublished(values: ["out", "out"], from: trigger.signal(activatedBy: 1).map { _ in "out" }) {
            trigger.activate(for: 1)
            trigger.activate(for: 1)
        }
    }

    @Test
    func differentActivationIndex() async {
        let trigger = Trigger()
        await expectNothingPublished(from: trigger.signal(activatedBy: 1), during: .seconds(1)) {
            trigger.activate(for: 2)
        }
    }

    @Test
    func hashableActivationIndex() async {
        let trigger = Trigger()
        await expectAtLeastEqualPublished(values: ["out"], from: trigger.signal(activatedBy: "index").map { _ in "out" }) {
            trigger.activate(for: "index")
        }
    }

    @Test
    func threadSafety() {
        let trigger = Trigger()
        DispatchQueue.concurrentPerform(iterations: 100) { index in
            let cancellable = trigger.signal(activatedBy: index % 2).sink { _ in }
            trigger.activate(for: index % 2)
            cancellable.cancel()
        }
    }
}
