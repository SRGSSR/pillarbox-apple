//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxAnalytics

import PillarboxExpectations
import Testing

@MainActor
@Suite(.serialized, .analytics)
struct CommandersActPageViewTests: CommandersActTestSuite {
    @Test
    func labelsMerging() {
        let pageView = CommandersActPageView(
            name: "name",
            type: "type",
            source: .init(page: .init(identifier: "pageview-source")),
            labels: [
                "pageview-label": "pageview",
                "common-label": "pageview",
                "page_id": "pageview",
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

        #expect(pageView.merging(globals: globals).allLabels() == [
            "consent_services": "service1,service2,service3",
            "profile_id": "profile",
            "globals-label": "globals",
            "pageview-label": "pageview",
            "common-label": "pageview",
            "page_id": "pageview-source",
        ])
    }

    @Test
    func labels() async {
        await expectAtLeastHits(
            page_view { labels in
                #expect(labels.page_type == "type")
                #expect(labels.page_name == "name")
                #expect(labels.navigation_level_0 == nil)
                #expect(labels.navigation_level_1 == "level_1")
                #expect(labels.navigation_level_2 == "level_2")
                #expect(labels.navigation_level_3 == "level_3")
                #expect(labels.navigation_level_4 == "level_4")
                #expect(labels.navigation_level_5 == "level_5")
                #expect(labels.navigation_level_6 == "level_6")
                #expect(labels.navigation_level_7 == "level_7")
                #expect(labels.navigation_level_8 == "level_8")
                #expect(labels.navigation_level_9 == nil)
                #expect(["phone", "tablet", "tvbox", "phone"].contains(labels.navigation_device))
                #expect(["mobile.ios", "tv.tvos", "desktop.macos"].contains(labels.vector_id))
                #expect(labels.app_library_version == Analytics.version)
                #expect(labels.navigation_app_site_name == "site")
                #expect(labels.platform_id == "platform")
                #expect(labels.navigation_property_type == "app")
                #expect(labels.content_bu_owner == "SRG")
                #expect(labels.consent_services == "service1,service2,service3")
                #expect(labels.page_id == "page")
            }
        ) {
            Analytics.shared.trackPageView(
                commandersAct: .init(
                    name: "name",
                    type: "type",
                    levels: [
                        "level_1",
                        "level_2",
                        "level_3",
                        "level_4",
                        "level_5",
                        "level_6",
                        "level_7",
                        "level_8",
                    ],
                    source: .init(page: .init(identifier: "page"))
                )
            )
        }
    }

    @Test(.requiresCrashSupport)
    func blankTitle() {
        expectCrash { Analytics.shared.trackPageView(commandersAct: .init(name: " ", type: "type")) }
    }

    @Test(.requiresCrashSupport)
    func blankType() {
        expectCrash { Analytics.shared.trackPageView(commandersAct: .init(name: "name", type: " ")) }
    }

    @Test
    func blankLevels() async {
        await expectAtLeastHits(
            page_view { labels in
                #expect(labels.page_type == "type")
                #expect(labels.page_name == "name")
                #expect(labels.navigation_level_1 == nil)
                #expect(labels.navigation_level_2 == nil)
                #expect(labels.navigation_level_3 == nil)
                #expect(labels.navigation_level_4 == nil)
                #expect(labels.navigation_level_5 == nil)
                #expect(labels.navigation_level_6 == nil)
                #expect(labels.navigation_level_7 == nil)
                #expect(labels.navigation_level_8 == nil)
            }
        ) {
            Analytics.shared.trackPageView(
                commandersAct: .init(
                    name: "name",
                    type: "type",
                    levels: [
                        " ",
                        " ",
                        " ",
                        " ",
                        " ",
                        " ",
                        " ",
                        " ",
                    ]
                )
            )
        }
    }

    @Test
    func customLabels() async {
        await expectAtLeastHits(
            page_view { labels in
                // Use `media_player_display`, a media-only key, so that its value can be parsed.
                #expect(labels.media_player_display == "value")
            }
        ) {
            Analytics.shared.trackPageView(
                commandersAct: .init(
                    name: "name",
                    type: "type",
                    labels: ["media_player_display": "value"]
                )
            )
        }
    }

    @Test
    func globals() async {
        await expectAtLeastHits(
            page_view { labels in
                #expect(labels.consent_services == "service1,service2,service3")
            }
        ) {
            Analytics.shared.trackPageView(commandersAct: .init(name: "name", type: "type"))
        }
    }
}
