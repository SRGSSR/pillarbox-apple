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
final class CommandersActHeartbeatTests: CommandersActTestSuite {
    private var cancellables = Set<AnyCancellable>()

    private static func player(from stream: PillarboxStreams.Stream, into cancellables: inout Set<AnyCancellable>) -> Player {
        let heartbeat = CommandersActHeartbeat(delay: 0.1, posInterval: 0.1, uptimeInterval: 0.2, queue: .main)
        let player = Player(item: .simple(url: stream.url))
        player.propertiesPublisher
            .sink { properties in
                heartbeat.update(
                    with: .init(playerProperties: properties, time: .zero, date: nil, metrics: nil),
                    source: .init(page: .init(identifier: "page"))
                ) { properties in
                    ["media_volume": properties.isMuted ? "0" : "100"]
                }
            }
            .store(in: &cancellables)
        return player
    }

    @Test
    func noHeartbeatInitially() async {
        _ = Self.player(from: .onDemand, into: &cancellables)
        await expectNoHits(during: .milliseconds(500))
    }

    @Test
    func onDemandHeartbeatAfterPlay() async {
        let player = Self.player(from: .onDemand, into: &cancellables)
        await expectAtLeastHits(pos(), pos()) {
            player.play()
        }
    }

    @Test
    func liveHeartbeatAfterPlay() async {
        let player = Self.player(from: .live, into: &cancellables)
        await expectAtLeastHits(pos(), uptime(), pos(), pos(), uptime()) {
            player.play()
        }
    }

    @Test
    func dvrHeartbeatAfterPlay() async {
        let player = Self.player(from: .dvr, into: &cancellables)
        await expectAtLeastHits(pos(), uptime(), pos(), pos(), uptime()) {
            player.play()
        }
    }

    @Test
    func noHeartbeatAfterPause() async {
        let player = Self.player(from: .onDemand, into: &cancellables)
        await expectAtLeastHits(pos()) {
            player.play()
        }
        await expectNoHits(during: .milliseconds(500)) {
            player.pause()
        }
    }

    @Test
    func heartbeatPropertyUpdate() async {
        let player = Self.player(from: .onDemand, into: &cancellables)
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
