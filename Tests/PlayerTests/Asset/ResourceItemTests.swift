//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import AVFoundation
import Combine
import PillarboxExpectations
import PillarboxStreams
import Testing

@MainActor
struct ResourceItemTests {
    private static func isPlaybackLikelyToKeepUpPublisher(for item: AVPlayerItem) -> AnyPublisher<Bool, Never> {
        item.publisher(for: \.isPlaybackLikelyToKeepUp)
            .removeDuplicates()
            .eraseToAnyPublisher()
    }

    @Test
    func nativePlayerItem() async {
        let item = Resource.simple(url: Stream.onDemand.url).playerItem(with: .default)
        let player = AVPlayer(playerItem: item)
        await expectAtLeastEqualPublished(
            values: [false, true],
            from: Self.isPlaybackLikelyToKeepUpPublisher(for: item)
        )
        withExtendedLifetime(player) {}
    }

    @Test
    func loadingPlayerItem() async {
        let item = Resource.loading().playerItem(with: .default)
        let player = AVPlayer(playerItem: item)
        await expectAtLeastEqualPublished(
            values: [false],
            from: Self.isPlaybackLikelyToKeepUpPublisher(for: item)
        )
        withExtendedLifetime(player) {}
    }

    @Test
    func failingPlayerItem() async {
        let item = Resource.failing(error: StructError()).playerItem(with: .default)
        let player = AVPlayer(playerItem: item)
        await expectAtLeastEqualPublished(
            values: [.unknown],
            from: item.statusPublisher()
        )
        withExtendedLifetime(player) {}
    }
}
