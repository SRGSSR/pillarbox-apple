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

private struct MockError: Error {}

@MainActor
struct ErrorTests {
    private static func errorCodePublisher(for player: Player) -> AnyPublisher<URLError.Code?, Never> {
        player.$error
            .map { error in
                guard let error else { return nil }
                return .init(rawValue: (error as NSError).code)
            }
            .eraseToAnyPublisher()
    }

    @Test
    func noStream() async {
        let player = Player()
        await expectNothingPublished(from: player.$error.dropFirst(), during: .milliseconds(500))
    }

    @Test
    func validStream() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        await expectNothingPublished(from: player.$error.dropFirst(), during: .milliseconds(500))
    }

    @Test
    func invalidStream() async {
        let player = Player(item: .simple(url: Stream.unavailable.url))
        await expectAtLeastEqualPublished(
            values: [.init(rawValue: NSURLErrorFileDoesNotExist)],
            from: Self.errorCodePublisher(for: player).dropFirst()
        )
    }

    @Test
    func reset() async {
        let player = Player(item: .simple(url: Stream.unavailable.url))
        await expectEventually(player.error != nil)
        player.removeAllItems()
        await expectEventually(player.error == nil)
    }

    @Test
    func notBusyWhenError() async {
        let player = Player(item: .simple(url: Stream.unavailable.url))
        await expectEventually(player.error != nil)
        #expect(!player.properties.isBusy)
    }

    @Test
    func errorType() async {
        let player = Player(item: .failing(with: MockError(), after: 0.1))
        await expectEventually(player.error is MockError)
    }

    @Test
    func unavailableErrorType() async {
        let player = Player(item: .unavailable(with: MockError(), after: 0.1))
        await expectEventually(player.error is MockError)
    }

    @Test
    func playbackErrorInBackground() async throws {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        await expectEventually(player.streamType, equals: .onDemand)
        let item = try #require(player.queuePlayer.currentItem)
        DispatchQueue.global().async {
            NotificationCenter.default.post(
                name: AVPlayerItem.failedToPlayToEndTimeNotification,
                object: item,
                userInfo: [AVPlayerItemFailedToPlayToEndTimeErrorKey: MockError()]
            )
        }
        await expectEventually(player.error is MockError)
    }
}
