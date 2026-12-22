//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import Foundation
import Nimble
import PillarboxStreams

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
final class AsyncAssetLoaderTests: TestCase {
    func testSuccess() {
        let player = Player(item: .init(assetLoaderType: AsyncAssetLoaderMock.self, input: "title"))
        expect(player.playbackState).toEventually(equal(.paused))
        expect(player.metadata.title).to(equal("title"))
    }

    func testFailure() {
        let player = Player(item: .init(assetLoaderType: AsyncAssetLoaderMock.self, input: nil))
        expect(player.error).toEventuallyNot(beNil())
    }
}
