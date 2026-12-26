//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer
@testable import PillarboxStandardConnector

import Combine
import Foundation
import PillarboxExpectations
import Testing

private enum StreamOnlyProvider: StandardAssetLoaderProvider {
    static func request(for input: URL) -> URLRequest {
        .init(url: input)
    }

    static func asset(from input: URL, metadata: PlayerData<EmptyCustomData>) -> Asset {
        .simple(url: input.appending(path: "stream"))
    }
}

private enum DownloadProvider: StandardAssetLoaderProvider {
    static func request(for input: URL) -> URLRequest {
        .init(url: input)
    }

    static func asset(from input: URL, metadata: PlayerData<EmptyCustomData>) -> Asset {
        .simple(url: input.appending(path: "stream"))
    }

    static func downloadableAssetPublisher(from input: URL, metadata: PlayerData<EmptyCustomData>) -> AnyPublisher<Asset, Never> {
        Just(.simple(url: input.appending(path: "download"))).eraseToAnyPublisher()
    }
}

struct StandardAssetLoaderTests {
    private static let input = URL(string: "https://www.server.com")!

    private static func metadata() throws -> PlayerData<EmptyCustomData> {
        try JSONDecoder().decode(PlayerData.self, from: Data("{}".utf8))
    }

    @Test
    func defaultDownloadableAsset() async throws {
        let publisher = StandardAssetLoader<StreamOnlyProvider>.downloadableAssetPublisher(from: Self.input, metadata: try Self.metadata())
            .map(\.resource.url)
        await expectOnlyEqualPublished(values: [Self.input.appending(path: "stream")], from: publisher)
    }

    @Test
    func customDownloadableAsset() async throws {
        let publisher = StandardAssetLoader<DownloadProvider>.downloadableAssetPublisher(from: Self.input, metadata: try Self.metadata())
            .map(\.resource.url)
        await expectOnlyEqualPublished(values: [Self.input.appending(path: "download")], from: publisher)
    }
}
