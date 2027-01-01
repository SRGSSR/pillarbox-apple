//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxCoreBusiness

import Combine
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

@MainActor
struct ErrorTests {
    // FIXME: This test is flaky. The player sometimes removes the failed item before its error log can be read.
    @Test
    func errorLog() async {
        let player = Player(item: .init(assetLoaderType: FailedAssetLoader.self, input: BlockingError(reason: .startDate(nil))))
        await expectEventually(player.systemPlayer.currentItem?.errorLog() != nil)
    }
}
