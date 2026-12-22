//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import AVFoundation
import PillarboxExpectations
import PillarboxStreams
import Testing

@MainActor
// swiftlint:disable:next attributes type_name
struct AVAsynchronousKeyValueLoadingPublisherTests {
    @Test
    func assetFetch() async throws {
        let asset = AVURLAsset(url: Stream.onDemand.url)
        let duration = try await waitForSingleOutput(from: asset.propertyPublisher(.duration))
        expectClose(duration.seconds, to: Stream.onDemand.duration.seconds, within: 1)
    }

    @Test
    func assetRepeatedFetch() async throws {
        let asset = AVURLAsset(url: Stream.onDemand.url)

        let duration1 = try await waitForSingleOutput(from: asset.propertyPublisher(.duration))
        expectClose(duration1.seconds, to: Stream.onDemand.duration.seconds, within: 1)

        let duration2 = try await waitForSingleOutput(from: asset.propertyPublisher(.duration))
        expectClose(duration2.seconds, to: Stream.onDemand.duration.seconds, within: 1)
    }

    @Test
    func assetFailedFetch() async {
        let asset = AVURLAsset(url: Stream.unavailable.url)
        await expectFailure(from: asset.propertyPublisher(.duration))
    }

    @Test
    func assetMultipleFetch() async throws {
        let asset = AVURLAsset(url: Stream.onDemand.url)
        let (duration, preferredRate) = try await waitForSingleOutput(from: asset.propertyPublisher(.duration, .preferredRate))
        expectClose(duration.seconds, to: Stream.onDemand.duration.seconds, within: 1)
        #expect(preferredRate == 1)
    }

    @Test
    func assetFailedMultipleFetch() async {
        let asset = AVURLAsset(url: Stream.unavailable.url)
        await expectFailure(from: asset.propertyPublisher(.duration, .preferredRate))
    }

    @Test
    func metadataItemFetch() async throws {
        let item = try #require(AVMetadataItem(identifier: .commonIdentifierTitle, value: "Title"))
        let title = try await waitForSingleOutput(from: item.propertyPublisher(.stringValue))
        #expect(title == "Title")
    }

    @Test
    func metadataItemFetchWithTypeMismatch() async throws {
        let item = try #require(AVMetadataItem(identifier: .commonIdentifierTitle, value: "Title"))
        let title = try await waitForSingleOutput(from: item.propertyPublisher(.dateValue))
        #expect(title == nil)
    }
}
