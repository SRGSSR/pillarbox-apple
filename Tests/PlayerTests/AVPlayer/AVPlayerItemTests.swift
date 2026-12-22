//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import AVFoundation
import PillarboxExpectations
import PillarboxStreams
import Testing

@MainActor
struct AVPlayerItemTests {
    @Test
    func nonLoadedItem() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        await expectAlways(item.timeRange == .invalid, during: .seconds(1))
    }

    @Test
    func onDemand() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = AVPlayer(playerItem: item)
        await expectEventually(item.timeRange != .invalid)
        withExtendedLifetime(player) {}
    }

    @Test
    func playerItemsWithRepeatOff() async {
        let items = [
            PlayerItem.simple(url: Stream.onDemand.url),
            PlayerItem.simple(url: Stream.shortOnDemand.url),
            PlayerItem.simple(url: Stream.live.url),
        ]
        await expectEventually(
            AVPlayerItem.playerItems(
                from: items,
                after: 0,
                repeatMode: .off,
                length: .max,
                reload: false,
                configuration: .default,
                resumeState: nil,
                limits: .none
            )
            .compactMap(\.url),
            equals: [
                Stream.onDemand.url,
                Stream.shortOnDemand.url,
                Stream.live.url,
            ]
        )
    }

    @Test
    func playerItemsWithRepeatOne() async {
        let items = [
            PlayerItem.simple(url: Stream.onDemand.url),
            PlayerItem.simple(url: Stream.shortOnDemand.url),
            PlayerItem.simple(url: Stream.live.url),
        ]
        await expectEventually(
            AVPlayerItem.playerItems(
                from: items,
                after: 0,
                repeatMode: .one,
                length: .max,
                reload: false,
                configuration: .default,
                resumeState: nil,
                limits: .none
            )
            .compactMap(\.url),
            equals: [
                Stream.onDemand.url,
                Stream.onDemand.url,
                Stream.shortOnDemand.url,
                Stream.live.url,
            ]
        )
    }

    @Test
    func playerItemsWithRepeatAll() async {
        let items = [
            PlayerItem.simple(url: Stream.onDemand.url),
            PlayerItem.simple(url: Stream.shortOnDemand.url),
            PlayerItem.simple(url: Stream.live.url),
        ]
        await expectEventually(
            AVPlayerItem.playerItems(
                from: items,
                after: 0,
                repeatMode: .all,
                length: .max,
                reload: false,
                configuration: .default,
                resumeState: nil,
                limits: .none
            )
            .compactMap(\.url),
            equals: [
                Stream.onDemand.url,
                Stream.shortOnDemand.url,
                Stream.live.url,
                Stream.onDemand.url,
            ]
        )
    }
}
