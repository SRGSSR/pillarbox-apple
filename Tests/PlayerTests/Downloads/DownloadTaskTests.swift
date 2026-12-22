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
struct DownloadTaskTests {
    private let session = DownloadSessionMock(name: "DownloadTests")

    @Test
    func withoutReusableMetadata() async throws {
        let metadata = PlayerMetadata(title: "title")
        let input = AssetLoaderMock.Input.playable(url: Stream.download.url, metadata: metadata)
        let publisher = AssetDownloadStoreMock.taskPublisher(
            id: "id",
            input: input,
            configuration: .default,
            reusableAssetMetadata: nil,
            session: session
        )
        let task = try await waitForSingleOutput(from: publisher)
        let sessionTask = try #require(task.wrappedValue)
        #expect(sessionTask.taskDescription == "id")
        #expect(task.assetMetadata.playerMetadata == metadata)
    }

    @Test
    func withReusableMetadata() async throws {
        let metadata = PlayerMetadata(title: "title")
        let input = AssetLoaderMock.Input.playable(url: Stream.download.url)
        let publisher = AssetDownloadStoreMock.taskPublisher(
            id: "id",
            input: input,
            configuration: .default,
            reusableAssetMetadata: .init(title: "title"),
            session: session
        )
        let task = try await waitForSingleOutput(from: publisher)
        #expect(task.wrappedValue == nil)
        #expect(task.assetMetadata.playerMetadata == metadata)
    }
}
#endif
