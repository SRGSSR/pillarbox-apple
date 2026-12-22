//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import Foundation
import PillarboxExpectations
import PillarboxStreams
import Testing

private enum AsyncAssetLoaderMock: AsyncAssetLoader {
    static func metadata(for input: String?) async throws -> String {
        try await Task.sleep(for: .milliseconds(100))
        guard let input else { throw URLError(.fileDoesNotExist) }
        return input
    }

    static func asset(from input: String?, metadata: String) -> Asset {
        .simple(url: Stream.onDemand.url)
    }

    static func playerMetadata(from input: String?, metadata: String?) -> PlayerMetadata {
        .init(title: metadata)
    }
}

@MainActor
struct AsyncAssetLoaderTests {
    @Test
    func success() async {
        let player = Player(item: .init(assetLoaderType: AsyncAssetLoaderMock.self, input: "title"))
        await expectEventually(player.playbackState, equals: .paused)
        #expect(player.metadata.title == "title")
    }

    @Test
    func failure() async {
        let player = Player(item: .init(assetLoaderType: AsyncAssetLoaderMock.self, input: nil))
        await expectEventually(player.error != nil)
    }
}
