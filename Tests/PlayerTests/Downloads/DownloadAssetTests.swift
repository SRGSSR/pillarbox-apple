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

#if os(iOS)
@MainActor
struct DownloadAssetTests {
    @Test
    func noSource() async {
        let playerMetadata = PlayerMetadata(imageSource: .none)
        let input = AssetLoaderMock.Input.playable(url: Stream.download.url, metadata: playerMetadata)
        let publisher = AssetDownloadStoreMock.assetPublisher(for: input)
            .map(\.assetMetadata.playerMetadata)
        await expectOnlyEqualPublished(values: [playerMetadata], from: publisher)
    }

    @Test
    func imageSource() async {
        let playerMetadata = PlayerMetadata(imageSource: .image(Data()))
        let input = AssetLoaderMock.Input.playable(url: Stream.download.url, metadata: playerMetadata)
        let publisher = AssetDownloadStoreMock.assetPublisher(for: input)
            .map(\.assetMetadata.playerMetadata)
        await expectOnlyEqualPublished(values: [playerMetadata], from: publisher)
    }

    @Test
    func urlSource() async throws {
        let url = try #require(Bundle.module.url(forResource: "pixel", withExtension: "jpg"))
        let input = AssetLoaderMock.Input.playable(url: Stream.download.url, metadata: PlayerMetadata(imageSource: .url(standardResolution: url)))
        let publisher = AssetDownloadStoreMock.assetPublisher(for: input)
            .map(\.assetMetadata.playerMetadata)
        await expectOnlyEqualPublished(values: [
            PlayerMetadata(imageSource: .image(try Data(contentsOf: url)))
        ], from: publisher)
    }

    @Test
    func failure() async {
        let url = URL(string: "https://localhost:8123/missing.jpg")!
        let source = ImageSource.url(standardResolution: url)
        let playerMetadata = PlayerMetadata(imageSource: source)
        let input = AssetLoaderMock.Input.playable(url: Stream.download.url, metadata: playerMetadata)
        let publisher = AssetDownloadStoreMock.assetPublisher(for: input)
            .map(\.assetMetadata.playerMetadata)
        await expectOnlyEqualPublished(values: [playerMetadata], from: publisher)
    }

    @Test
    func ignoreMetadataUpdate() async throws {
        let url = try #require(Bundle.module.url(forResource: "pixel", withExtension: "jpg"))
        let playerMetadata1 = PlayerMetadata(imageSource: .none)
        let playerMetadata2 = PlayerMetadata(imageSource: .image(try Data(contentsOf: url)))
        let input = AssetLoaderMock.Input.playable(url: Stream.download.url, metadata: playerMetadata1, updatedWithMetadata: playerMetadata2)
        let publisher = AssetDownloadStoreMock.assetPublisher(for: input)
            .map(\.assetMetadata.playerMetadata)
        await expectOnlyEqualPublished(values: [playerMetadata1], from: publisher)
    }
}
#endif
