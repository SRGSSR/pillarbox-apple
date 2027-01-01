//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxAnalytics

import PillarboxExpectations
import PillarboxPlayer
import PillarboxStreams
import Testing

@MainActor
@Suite(.serialized, .analytics)
struct CommandersActTrackerMetadataTests: CommandersActTestSuite {
    @Test
    func whenInitialized() async {
        var player: Player?
        await expectAtLeastHits(
            play { labels in
                #expect(labels.consent_services == "service1,service2,service3")
                #expect(labels.media_airplay_on == false)
                #expect(labels.media_audio_track == "UND")
                #expect(labels.media_player_display == "Pillarbox")
                #expect(labels.media_player_version == PackageInfo.version)
                #expect(labels.media_title == "name")
                #expect(labels.media_volume != nil)
            }
        ) {
             player = Player(item: .simple(
                url: Stream.shortOnDemand.url,
                trackerAdapters: [
                    CommandersActTracker.adapter(configuration: nil) { _ in .test }
                ]
            ))
            player?.playbackSpeed = 0.5
            player?.play()
        }
    }

    @Test
    func whenDestroyed() async {
        var player: Player? = Player(item: .simple(
            url: Stream.shortOnDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))

        await expectAtLeastHits(play()) {
            player?.play()
        }

        await expectAtLeastHits(
            stop { labels in
                #expect(labels.media_player_display == "Pillarbox")
                #expect(labels.media_player_version == PackageInfo.version)
                #expect(labels.media_volume != nil)
                #expect(labels.media_title == "name")
                #expect(labels.media_audio_track == "UND")
            }
        ) {
            player = nil
        }
    }

    @Test
    func muted() async {
        var player: Player?
        await expectAtLeastHits(
            play { labels in
                #expect(labels.media_volume == 0)
            }
        ) {
             player = Player(item: .simple(
                url: Stream.shortOnDemand.url,
                trackerAdapters: [
                    CommandersActTracker.adapter(configuration: nil) { _ in .test }
                ]
            ))
            player?.isMuted = true
            player?.play()
        }
    }

    @Test
    func audioTrack() async {
        let player = Player(item: .simple(
            url: Stream.onDemandWithOptions.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))

        player.setMediaSelectionPreference(.on(languages: "fr"), for: .audible)
        await expectAtLeastHits(play()) {
            player.play()
        }

        await expectAtLeastHits(
            pause { labels in
                #expect(labels.media_audio_track == "FR")
            }
        ) {
            player.pause()
        }
    }

    @Test
    func subtitlesOff() async {
        let player = Player(item: .simple(
            url: Stream.onDemandWithOptions.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))

        await expectAtLeastHits(play()) {
            player.play()
        }
        player.select(mediaOption: .off, for: .legible)
        await expectEventually(player.currentMediaOption(for: .legible), equals: .off)

        await expectAtLeastHits(
            pause { labels in
                #expect(labels.media_subtitles_on == false)
            }
        ) {
            player.pause()
        }
    }

    @Test
    func subtitlesOn() async {
        let player = Player(item: .simple(
            url: Stream.onDemandWithOptions.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))

        player.setMediaSelectionPreference(.on(languages: "fr"), for: .legible)
        await expectAtLeastHits(play()) {
            player.play()
        }

        await expectAtLeastHits(
            pause { labels in
                #expect(labels.media_subtitles_on == true)
                #expect(labels.media_subtitle_selection == "FR")
            }
        ) {
            player.pause()
        }
    }
}
