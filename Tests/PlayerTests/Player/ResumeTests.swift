//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import CoreMedia
import PillarboxExpectations
import PillarboxStreams
import Testing

@MainActor
struct ResumeTests {
    @Test
    func resumeInFirstItemAtCreationTime() async {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item)
        let time = CMTime(value: 11, timescale: 1)
        player.resume(at(time), in: item)
        await expectEventually(player.time(), equals: time)
    }

    @Test
    func resumeInSecondItemAtCreationTime() async {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        let time = CMTime(value: 11, timescale: 1)
        player.resume(at(time), in: item2)
        #expect(player.currentItem == item2)
        await expectEventually(player.time(), equals: time)
    }

    @Test
    func resumeInCurrentItem() async {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item)
        await expectEventually(player.playbackState, equals: .paused)
        let time = CMTime(value: 11, timescale: 1)
        player.resume(at(time), in: item)
        await expectEventually(player.time(), equals: time)
    }

    @Test
    func resumeInNonCurrentItem() async {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        await expectEventually(player.playbackState, equals: .paused)
        let time = CMTime(value: 11, timescale: 1)
        player.resume(at(time), in: item2)
        #expect(player.currentItem == item2)
        await expectEventually(player.time(), equals: time)
    }

    @Test
    func resumeAtInvalidTime() async {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item)
        await expectEventually(player.playbackState, equals: .paused)
        player.seek(at(.init(value: 11, timescale: 1))) { _ in }
        await expectEventually(player.time(), equals: CMTime(value: 11, timescale: 1))
        player.resume(at(.invalid), in: item)
        await expectAlways(player.time() == CMTime(value: 11, timescale: 1), during: .seconds(1))
    }

    @Test
    func resumeInUnknownItem() async {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let unknownItem = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item)
        await expectEventually(player.playbackState, equals: .paused)
        player.resume(at(.init(value: 11, timescale: 1)), in: unknownItem)
        #expect(player.currentItem == item)
        #expect(player.time() == .zero)
    }

    @Test
    func resumeInPreviouslyLoadedItemAfterReplacement() async {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item1)
        await expectEventually(player.playbackState, equals: .paused)

        player.items = [item2]
        await expectEventually(player.playbackState, equals: .paused)

        let time = CMTime(value: 11, timescale: 1)
        player.items = [item1]
        player.resume(at(time), in: item1)
        await expectEventually(player.time(), equals: time)
    }

    @Test
    func resumeIsAppliedOnce() async {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        let time = CMTime(value: 11, timescale: 1)
        player.resume(at(time), in: item1)
        await expectEventually(player.time(), equals: time)
        player.currentItem = item2
        player.currentItem = item1
        await expectEventually(player.time(), equals: .zero)
    }
}
