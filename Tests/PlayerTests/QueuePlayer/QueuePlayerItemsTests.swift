//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import AVFoundation
import PillarboxStreams
import Testing

@MainActor
struct QueuePlayerItemsTests {
    @Test
    func replaceItemsWithEmptyList() {
        let item1 = AVPlayerItem(url: Stream.onDemand.url)
        let item2 = AVPlayerItem(url: Stream.onDemand.url)
        let item3 = AVPlayerItem(url: Stream.onDemand.url)
        let player = QueuePlayer(items: [item1, item2, item3])
        player.replaceItems(with: [])
        #expect(player.items().isEmpty)
    }

    @Test
    func replaceItemsWhenEmpty() {
        let player = QueuePlayer()
        let item1 = AVPlayerItem(url: Stream.onDemand.url)
        let item2 = AVPlayerItem(url: Stream.onDemand.url)
        let item3 = AVPlayerItem(url: Stream.onDemand.url)
        player.replaceItems(with: [item1, item2, item3])
        #expect(player.items() == [item1, item2, item3])
    }

    @Test
    func replaceItemsWithOtherItems() {
        let item1 = AVPlayerItem(url: Stream.onDemand.url)
        let item2 = AVPlayerItem(url: Stream.onDemand.url)
        let item3 = AVPlayerItem(url: Stream.onDemand.url)
        let player = QueuePlayer(items: [item1, item2, item3])
        let item4 = AVPlayerItem(url: Stream.onDemand.url)
        let item5 = AVPlayerItem(url: Stream.onDemand.url)
        player.replaceItems(with: [item4, item5])
        #expect(player.items() == [item4, item5])
    }

    @Test
    func replaceItemsWithPreservedCurrentItem() {
        let item1 = AVPlayerItem(url: Stream.onDemand.url)
        let item2 = AVPlayerItem(url: Stream.onDemand.url)
        let item3 = AVPlayerItem(url: Stream.onDemand.url)
        let player = QueuePlayer(items: [item1, item2, item3])
        let item4 = AVPlayerItem(url: Stream.onDemand.url)
        player.replaceItems(with: [item1, item4])
        #expect(player.items() == [item1, item4])
    }

    @Test
    func replaceItemsWithIdenticalItems() {
        let item1 = AVPlayerItem(url: Stream.onDemand.url)
        let item2 = AVPlayerItem(url: Stream.onDemand.url)
        let player = QueuePlayer(items: [item1, item2])
        player.replaceItems(with: [item1, item2])
        #expect(player.items() == [item1, item2])
    }

    @Test
    func replaceItemsWithNextItems() {
        let item1 = AVPlayerItem(url: Stream.onDemand.url)
        let item2 = AVPlayerItem(url: Stream.onDemand.url)
        let item3 = AVPlayerItem(url: Stream.onDemand.url)
        let player = QueuePlayer(items: [item1, item2, item3])
        player.replaceItems(with: [item2, item3])
        #expect(player.items() == [item2, item3])
    }

    @Test
    func replaceItemsWithPreviousItems() {
        let item2 = AVPlayerItem(url: Stream.onDemand.url)
        let item3 = AVPlayerItem(url: Stream.onDemand.url)
        let player = QueuePlayer(items: [item2, item3])
        let item1 = AVPlayerItem(url: Stream.onDemand.url)
        player.replaceItems(with: [item1, item2, item3])
        #expect(player.items() == [item1, item2, item3])
    }

    @Test
    func replaceItemsLastReplacementWins() {
        let player = QueuePlayer()
        let item1 = AVPlayerItem(url: Stream.onDemand.url)
        let item2 = AVPlayerItem(url: Stream.onDemand.url)
        player.replaceItems(with: [item1, item2])
        player.replaceItems(with: [item1])
        #expect(player.items() == [item1])
    }
}
