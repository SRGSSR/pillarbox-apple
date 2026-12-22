//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import PillarboxExpectations
import PillarboxStreams
import Testing

@MainActor
struct PlayerLimitsTests {
    private static let limits = PlayerLimits(
        preferredPeakBitRate: 100,
        preferredPeakBitRateForExpensiveNetworks: 200,
        preferredMaximumResolution: .init(width: 100, height: 200),
        preferredMaximumResolutionForExpensiveNetworks: .init(width: 300, height: 400)
    )

    @Test
    func defaultValues() {
        let limits = PlayerLimits()
        #expect(limits.preferredPeakBitRate == 0)
        #expect(limits.preferredPeakBitRateForExpensiveNetworks == 0)
        #expect(limits.preferredMaximumResolution == .zero)
        #expect(limits.preferredMaximumResolutionForExpensiveNetworks == .zero)
    }

    @Test
    func customValues() {
        let limits = PlayerLimits(
            preferredPeakBitRate: 100,
            preferredPeakBitRateForExpensiveNetworks: 200,
            preferredMaximumResolution: .init(width: 100, height: 200),
            preferredMaximumResolutionForExpensiveNetworks: .init(width: 300, height: 400)
        )
        #expect(limits.preferredPeakBitRate == 100)
        #expect(limits.preferredPeakBitRateForExpensiveNetworks == 200)
        #expect(limits.preferredMaximumResolution == .init(width: 100, height: 200))
        #expect(limits.preferredMaximumResolutionForExpensiveNetworks == .init(width: 300, height: 400))
    }

    @Test
    func appliedDefaultValues() {
        let player = Player(items: [
            .simple(url: Stream.onDemand.url),
            .simple(url: Stream.mediumOnDemand.url),
        ])
        player.queuePlayer.items().forEach { item in
            #expect(item.preferredPeakBitRate == 0)
            #expect(item.preferredPeakBitRateForExpensiveNetworks == 0)
            #expect(item.preferredMaximumResolution == .zero)
            #expect(item.preferredMaximumResolutionForExpensiveNetworks == .zero)
        }
    }

    @Test
    func appliedInitialValues() {
        let player = Player(items: [
            .simple(url: Stream.onDemand.url),
            .simple(url: Stream.mediumOnDemand.url),
        ])
        player.limits = Self.limits
        player.queuePlayer.items().forEach { item in
            #expect(item.preferredPeakBitRate == 100)
            #expect(item.preferredPeakBitRateForExpensiveNetworks == 200)
            #expect(item.preferredMaximumResolution == .init(width: 100, height: 200))
            #expect(item.preferredMaximumResolutionForExpensiveNetworks == .init(width: 300, height: 400))
        }
    }

    @Test
    func loadedItem() async {
        let player = Player(item: .playable(url: Stream.onDemand.url, after: 0.1))
        player.limits = Self.limits
        await expectEventually(player.playbackState, equals: .paused)
        player.queuePlayer.items().forEach { item in
            #expect(item.preferredPeakBitRate == 100)
            #expect(item.preferredPeakBitRateForExpensiveNetworks == 200)
            #expect(item.preferredMaximumResolution == .init(width: 100, height: 200))
            #expect(item.preferredMaximumResolutionForExpensiveNetworks == .init(width: 300, height: 400))
        }
    }
}
