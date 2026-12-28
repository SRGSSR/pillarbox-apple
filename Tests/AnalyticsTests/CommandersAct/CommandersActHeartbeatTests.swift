//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxAnalytics
@testable import PillarboxPlayer

import Combine
import PillarboxStreams
import Testing

@MainActor
@Suite(.serialized, .analytics)
struct CommandersActHeartbeatTests: CommandersActTestSuite {
    private static func enableHeartbeat(for player: Player) -> AnyCancellable {
        let heartbeat = CommandersActHeartbeat(delay: 0.1, posInterval: 0.1, uptimeInterval: 0.2, queue: .main)
        return player.propertiesPublisher
            .sink { properties in
                heartbeat.update(
                    with: .init(playerProperties: properties, time: .zero, date: nil, metrics: nil),
                    source: .init(page: .init(identifier: "page"))
                ) { properties in
                    ["media_volume": properties.isMuted ? "0" : "100"]
                }
            }
    }

    @Test
    func noHeartbeatInitially() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        let cancellable = Self.enableHeartbeat(for: player)
        await expectNoHits(during: .milliseconds(500))
        withExtendedLifetime((player, cancellable)) {}
    }

    @Test
    func onDemandHeartbeatAfterPlay() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        let cancellable = Self.enableHeartbeat(for: player)
        await expectAtLeastHits(pos(), pos()) {
            player.play()
        }
        withExtendedLifetime(cancellable) {}
    }

    @Test
    func liveHeartbeatAfterPlay() async {
        let player = Player(item: .simple(url: Stream.live.url))
        let cancellable = Self.enableHeartbeat(for: player)
        await expectAtLeastHits(pos(), uptime(), pos(), pos(), uptime()) {
            player.play()
        }
        withExtendedLifetime(cancellable) {}
    }

    @Test
    func dvrHeartbeatAfterPlay() async {
        let player = Player(item: .simple(url: Stream.dvr.url))
        let cancellable = Self.enableHeartbeat(for: player)
        await expectAtLeastHits(pos(), uptime(), pos(), pos(), uptime()) {
            player.play()
        }
        withExtendedLifetime(cancellable) {}
    }

    @Test
    func noHeartbeatAfterPause() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        let cancellable = Self.enableHeartbeat(for: player)
        await expectAtLeastHits(pos()) {
            player.play()
        }
        await expectNoHits(during: .milliseconds(500)) {
            player.pause()
        }
        withExtendedLifetime(cancellable) {}
    }

    @Test
    func heartbeatPropertyUpdate() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        let cancellable = Self.enableHeartbeat(for: player)
        await expectAtLeastHits(
            pos { labels in
                #expect(labels.media_volume != nil)
                #expect(labels.media_volume != 0)
            }
        ) {
            player.play()
        }
        await expectAtLeastHits(
            pos { labels in
                #expect(labels.media_volume == 0)
            }
        ) {
            player.isMuted = true
        }
        withExtendedLifetime(cancellable) {}
    }

    @Test
    func sourceLabels() async {
        let player = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(
                    configuration: .init(page: .init(identifier: "page"))
                ) { _ in .test },
            ]
        ))
        await expectAtLeastHits(
            play { labels in
                #expect(labels.page_id == "page")
            }
        ) {
            player.play()
        }
    }
}
