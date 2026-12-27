//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxMonitoring

import Foundation
import PillarboxExpectations
import PillarboxPlayer
import PillarboxStreams
import Testing

@MainActor
@Suite(.serialized)
struct MetricsTrackerTests: MonitoringTestSuite {
    @Test
    func entirePlayback() async {
        let player = Player(item: .simple(
            url: Stream.shortOnDemand.url,
            trackerAdapters: [
                MetricsTracker.adapter(configuration: .test) { _ in .test }
            ]
        ))
        await expectAtLeastHits(
            start(),
            heartbeat(),
            stop { payload in
                expectClose(payload.data.position, to: 1000, within: 100)
            }
        ) {
            player.play()
        }
    }

    @Test
    func playbackError() async {
        let player = Player(item: .simple(
            url: Stream.unavailable.url,
            trackerAdapters: [
                MetricsTracker.adapter(configuration: .test) { _ in .test }
            ]
        ))
        await expectAtLeastHits(
            start(),
            error { payload in
                let data = payload.data
                #expect(data.name == "NSURLErrorDomain(-1100)")
                #expect(data.message == "The requested URL was not found on this server.")
                #expect(data.position == nil)
                #expect(!data.vpn)
            }
        ) {
            player.play()
        }
    }

    @Test
    func noStopWithoutStart() async {
        var player: Player? = Player(item: .simple(
            url: Stream.shortOnDemand.url,
            trackerAdapters: [
                MetricsTracker.adapter(configuration: .test) { _ in .test }
            ]
        ))
        _ = player
        await expectNoHits(during: .milliseconds(500)) {
            player = nil
        }
    }

    @Test
    func heartbeats() async {
        let player = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                MetricsTracker.adapter(configuration: .heartbeatTest) { _ in .test }
            ]
        ))
        await expectAtLeastHits(start(), heartbeat(), heartbeat()) {
            player.play()
        }
    }

    @Test
    func sessionIdentifierRenewalWhenReplayingAfterEnd() async {
        let player = Player(item: .simple(
            url: Stream.shortOnDemand.url,
            trackerAdapters: [
                MetricsTracker.adapter(configuration: .test) { _ in .test }
            ]
        ))
        var sessionId: String?
        await expectAtLeastHits(
            start { payload in
                sessionId = payload.sessionId
            },
            heartbeat { payload in
                #expect(payload.sessionId == sessionId)
            },
            stop { payload in
                #expect(payload.sessionId == sessionId)
            }
        ) {
            player.play()
        }
        await expectAtLeastHits(
            start { payload in
                #expect(payload.sessionId != sessionId)
            }
        ) {
            player.replay()
        }
    }

    @Test
    func sessionIdentifierRenewalWhenReplayingAfterFatalError() async {
        let player = Player(item: .simple(
            url: Stream.unavailable.url,
            trackerAdapters: [
                MetricsTracker.adapter(configuration: .test) { _ in .test }
            ]
        ))
        var sessionId: String?
        await expectAtLeastHits(
            start { payload in
                sessionId = payload.sessionId
            },
            error { payload in
                #expect(payload.sessionId == sessionId)
            }
        )
        await expectAtLeastHits(
            start { payload in
                #expect(payload.sessionId != sessionId)
            }
        ) {
            player.replay()
        }
    }

    @Test
    func sessionIdentifierClearedAfterPlaybackEnd() async {
        let player = Player(item: .simple(
            url: Stream.shortOnDemand.url,
            trackerAdapters: [
                MetricsTracker.adapter(configuration: .test) { _ in .test }
            ]
        ))
        await expectAtLeastHits(
            start(),
            heartbeat(),
            stop()
        ) {
            player.play()
        }
        #expect(player.currentSessionIdentifiers(trackedBy: MetricsTracker.self).isEmpty)
    }

    @Test
    func sessionIdentifierPersistenceAfterFatalError() async throws {
        let player = Player(item: .simple(
            url: Stream.unavailable.url,
            trackerAdapters: [
                MetricsTracker.adapter(configuration: .test) { _ in .test }
            ]
        ))
        var sessionId: String?
        await expectAtLeastHits(
            start { payload in
                sessionId = payload.sessionId
            },
            error()
        )
        let currentSessionId = try #require(sessionId)
        #expect(player.currentSessionIdentifiers(trackedBy: MetricsTracker.self) == [currentSessionId])
    }

    @Test
    func payloads() async {
        let player = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                MetricsTracker.adapter(configuration: .test) { _ in .test }
            ]
        ))
        await expectAtLeastHits(
            start { payload in
                #expect(payload.version == 1)

                let data = payload.data

                let application = data.application
                #expect(application.id != nil)
                #expect(application.version != nil)

                let device = data.device
                #expect(device.id != nil)
                #expect(!device.model.isEmpty)
                #expect(!device.type.isEmpty)

                let media = data.media
                #expect(media.assetUrl == URL(string: "https://localhost/asset.m3u8"))
                #expect(media.id == "identifier")
                #expect(media.metadataUrl == URL(string: "https://localhost/metadata.json"))
                #expect(media.metadataHeaders == ["X-Trace-Id": "12345"])

                let os = data.os
                #expect(!os.name.isEmpty)
                #expect(!os.version.isEmpty)

                let player = data.player
                #expect(player.name == "Pillarbox")
                #expect(player.version == Player.version)
                #expect(player.language != nil)
            },
            heartbeat { payload in
                #expect(payload.version == 1)

                let data = payload.data
                #expect(!data.airplay)
                #expect(data.streamType == "On-demand")
            }
        ) {
            player.play()
        }
    }

    @Test
    func repeatOne() async {
        let player = Player(item: .simple(
            url: Stream.shortOnDemand.url,
            trackerAdapters: [
                MetricsTracker.adapter(configuration: .test) { _ in .test }
            ]
        ))
        player.repeatMode = .one
        await expectAtLeastHits(start(), heartbeat(), stop(), start(), heartbeat(), stop()) {
            player.play()
        }
    }
}
