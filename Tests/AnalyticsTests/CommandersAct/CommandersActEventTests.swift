//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxAnalytics

import PillarboxExpectations
import TCServerSide
import Testing

@MainActor
@Suite(.serialized, .analytics)
struct CommandersActEventTests: CommandersActTestSuite {
    @Test
    func labelsMerging() {
        let event = CommandersActEvent(
            name: "name",
            source: .init(page: .init(identifier: "event-source")),
            labels: [
                "event-label": "event",
                "common-label": "event",
                "page_id": "event",
            ]
        )
        let globals = CommandersActGlobals(
            consentServices: ["service1,service2,service3"],
            profileIdentifier: "profile",
            labels: [
                "globals-label": "globals",
                "common-label": "globals",
                "page_id": "globals",
            ]
        )

        #expect(event.merging(globals: globals).allLabels() == [
            "consent_services": "service1,service2,service3",
            "profile_id": "profile",
            "globals-label": "globals",
            "event-label": "event",
            "common-label": "event",
            "page_id": "event-source",
        ])
    }

    @Test
    func labels() async {
        await expectAtLeastHits(
            custom(name: "name") { labels in
                #expect(labels.page_id == "page")
            }
        ) {
            Analytics.shared.sendEvent(commandersAct: .init(
                name: "name",
                source: .init(page: .init(identifier: "page"))
            ))
        }
    }

    @Test(.requiresCrashSupport)
    func blankName() {
        expectCrash { Analytics.shared.sendEvent(commandersAct: .init(name: " ")) }
    }

    @Test
    func name() async {
        await expectAtLeastHits(custom(name: "name")) {
            Analytics.shared.sendEvent(commandersAct: .init(name: "name"))
        }
    }

    @Test
    func customLabels() async {
        await expectAtLeastHits(
            custom(name: "name") { labels in
                // Use `media_player_display`, a media-only key, so that its value can be parsed.
                #expect(labels.media_player_display == "value")
            }
        ) {
            Analytics.shared.sendEvent(commandersAct: .init(
                name: "name",
                labels: ["media_player_display": "value"]
            ))
        }
    }

    @Test
    func uniqueIdentifier() async {
        let identifier = TCPredefinedVariables.sharedInstance().uniqueIdentifier()
        await expectAtLeastHits(
            custom(name: "name") { labels in
                #expect(labels.context.device.sdk_id == identifier)
                #expect(labels.user.consistent_anonymous_id == identifier)
            }
        ) {
            Analytics.shared.sendEvent(commandersAct: .init(name: "name"))
        }
    }

    @Test
    func globals() async {
        await expectAtLeastHits(
            custom(name: "name") { labels in
                #expect(labels.consent_services == "service1,service2,service3")
                #expect(labels.profile_id == "profile")
            }
        ) {
            Analytics.shared.sendEvent(commandersAct: .init(name: "name"))
        }
    }
}
