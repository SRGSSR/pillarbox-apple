//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxCoreBusiness

import AVFoundation
import Combine
import os
import PillarboxExpectations
import PillarboxPlayer
import Testing

private enum FailedAssetLoader: AssetLoader {
    static func metadataPublisher(for input: Error) -> AnyPublisher<Void, any Error> {
        Fail(error: input).eraseToAnyPublisher()
    }

    static func asset(from input: Error, metadata: Void) -> Asset {
        .unavailable(with: input)
    }

    static func playerMetadata(from input: Error, metadata: Void?) -> PlayerMetadata {
        .empty
    }
}

// Failed items can be removed from the player at any time. Retains them so that their error log can still be read.
private final class ItemRecorder: Sendable {
    private let items = OSAllocatedUnfairLock(uncheckedState: [AVPlayerItem]())
    private let cancellable = OSAllocatedUnfairLock<AnyCancellable?>(uncheckedState: nil)

    var hasErrorLog: Bool {
        items.withLockUnchecked(\.self).contains { $0.errorLog() != nil }
    }

    init(player: AVPlayer) {
        let subscription = player.publisher(for: \.currentItem)
            .compactMap(\.self)
            .sink { [items] item in
                items.withLockUnchecked { $0.append(item) }
            }
        cancellable.withLockUnchecked { $0 = subscription }
    }
}

@MainActor
struct ErrorTests {
    @Test
    func errorLog() async {
        let player = Player(item: .init(assetLoaderType: FailedAssetLoader.self, input: BlockingError(reason: .startDate(nil))))
        let recorder = ItemRecorder(player: player.systemPlayer)
        await expectEventually(recorder.hasErrorLog)
    }
}
