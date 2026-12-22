//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import Combine
import CoreMedia
import PillarboxCore
import PillarboxExpectations
import PillarboxStreams
import Testing

@MainActor
struct PlayerPublisherTests {
    private static func bufferingPublisher(for player: Player) -> AnyPublisher<Bool, Never> {
        player.propertiesPublisher
            .slice(at: \.isBuffering)
            .eraseToAnyPublisher()
    }

    private static func presentationSizePublisher(for player: Player) -> AnyPublisher<CGSize?, Never> {
        player.propertiesPublisher
            .slice(at: \.presentationSize)
            .eraseToAnyPublisher()
    }

    private static func itemStatusPublisher(for player: Player) -> AnyPublisher<ItemStatus, Never> {
        player.propertiesPublisher
            .slice(at: \.itemStatus)
            .eraseToAnyPublisher()
    }

    private static func durationPublisher(for player: Player) -> AnyPublisher<CMTime, Never> {
        player.propertiesPublisher
            .slice(at: \.duration)
            .eraseToAnyPublisher()
    }

    private static func seekableTimeRangePublisher(for player: Player) -> AnyPublisher<CMTimeRange, Never> {
        player.propertiesPublisher
            .slice(at: \.seekableTimeRange)
            .eraseToAnyPublisher()
    }

    @Test
    func bufferingEmpty() async {
        let player = Player()
        await expectAtLeastEqualPublished(
            values: [false],
            from: Self.bufferingPublisher(for: player)
        )
    }

    @Test
    func buffering() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        await expectAtLeastEqualPublished(
            values: [true, false],
            from: Self.bufferingPublisher(for: player)
        )
    }

    @Test
    func presentationSizeEmpty() async {
        let player = Player()
        await expectAtLeastEqualPublished(
            values: [nil],
            from: Self.presentationSizePublisher(for: player)
        )
    }

    @Test
    func presentationSize() async {
        let player = Player(item: .simple(url: Stream.shortOnDemand.url))
        await expectAtLeastEqualPublished(
            values: [nil, CGSize(width: 640, height: 360), nil],
            from: Self.presentationSizePublisher(for: player)
        ) {
            player.play()
        }
    }

    @Test
    func itemStatusEmpty() async {
        let player = Player()
        await expectAtLeastEqualPublished(
            values: [.unknown],
            from: Self.itemStatusPublisher(for: player)
        )
    }

    @Test
    func consumedItemStatusLifeCycle() async {
        let player = Player(item: .simple(url: Stream.shortOnDemand.url))
        await expectAtLeastEqualPublished(
            values: [.unknown, .readyToPlay, .ended, .unknown],
            from: Self.itemStatusPublisher(for: player)
        ) {
            player.play()
        }
    }

    @Test
    func pausedItemStatusLifeCycle() async {
        let player = Player(item: .simple(url: Stream.shortOnDemand.url))
        await expectAtLeastEqualPublished(
            values: [.unknown, .readyToPlay, .ended],
            from: Self.itemStatusPublisher(for: player)
        ) {
            player.actionAtItemEnd = .pause
            player.play()
        }
        await expectAtLeastEqualPublished(
            values: [.readyToPlay],
            from: Self.itemStatusPublisher(for: player).dropFirst()
        ) {
            player.seek(to: .zero)
        }
    }

    @Test
    func pausedMp3ItemStatusLifeCycle() async {
        let player = Player(item: .simple(url: Stream.bundledMp3.url))
        await expectAtLeastEqualPublished(
            values: [.unknown, .readyToPlay, .ended],
            from: Self.itemStatusPublisher(for: player)
        ) {
            player.actionAtItemEnd = .pause
            player.play()
        }
        await expectAtLeastEqualPublished(
            values: [.readyToPlay],
            from: Self.itemStatusPublisher(for: player).dropFirst()
        ) {
            player.seek(to: .zero)
        }
    }

    @Test
    func durationEmpty() async {
        let player = Player()
        await expectAtLeastPublished(
            values: [.invalid],
            from: Self.durationPublisher(for: player),
            to: beClose(within: 1)
        )
    }

    @Test
    func duration() async {
        let player = Player(item: .simple(url: Stream.shortOnDemand.url))
        await expectAtLeastPublished(
            values: [.invalid, Stream.shortOnDemand.duration, .invalid],
            from: Self.durationPublisher(for: player),
            to: beClose(within: 1)
        ) {
            player.play()
        }
    }

    @Test
    func seekableTimeRangeEmpty() async {
        let player = Player()
        await expectAtLeastEqualPublished(
            values: [.invalid],
            from: Self.seekableTimeRangePublisher(for: player)
        )
    }

    @Test
    func seekableTimeRangeLifeCycle() async {
        let player = Player(item: .simple(url: Stream.shortOnDemand.url))
        await expectAtLeastPublished(
            values: [
                .invalid,
                CMTimeRange(start: .zero, duration: Stream.shortOnDemand.duration),
                .invalid,
            ],
            from: Self.seekableTimeRangePublisher(for: player),
            to: beClose(within: 1)
        ) {
            player.play()
        }
    }
}
