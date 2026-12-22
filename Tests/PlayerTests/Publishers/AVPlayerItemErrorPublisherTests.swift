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
struct AVPlayerItemErrorPublisherTests {
    private static func errorCodePublisher(for item: AVPlayerItem) -> AnyPublisher<URLError.Code, Never> {
        item.errorPublisher()
            .map { .init(rawValue: ($0 as NSError).code) }
            .eraseToAnyPublisher()
    }

    @Test
    func noError() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = AVPlayer(playerItem: item)
        await expectNothingPublished(from: item.errorPublisher(), during: .milliseconds(500))
        withExtendedLifetime(player) {}
    }

    @Test
    func m3u8Error() async {
        let item = AVPlayerItem(url: Stream.unavailable.url)
        let player = AVPlayer(playerItem: item)
        await expectAtLeastEqualPublished(values: [
            URLError.fileDoesNotExist
        ], from: Self.errorCodePublisher(for: item))
        withExtendedLifetime(player) {}
    }

    @Test
    func mp3Error() async {
        let item = AVPlayerItem(url: Stream.unavailableMp3.url)
        let player = AVPlayer(playerItem: item)
        await expectAtLeastEqualPublished(values: [
            URLError.fileDoesNotExist
        ], from: Self.errorCodePublisher(for: item))
        withExtendedLifetime(player) {}
    }
}
