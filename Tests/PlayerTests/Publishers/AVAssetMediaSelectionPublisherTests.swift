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
struct AVAssetMediaSelectionProviderPublisherTests {
    @Test
    func fetch() async throws {
        let asset = AVURLAsset(url: Stream.onDemandWithOptions.url)
        let provider = try await waitForSingleOutput(from: asset.mediaSelectionProviderPublisher())
        #expect(provider.mediaSelectorProvider(for: .audible) != nil)
        #expect(provider.mediaSelectorProvider(for: .legible) != nil)
    }

    @Test
    func fetchWithoutSelectionAvailable() async throws {
        let asset = AVURLAsset(url: Stream.onDemandWithoutOptions.url)
        let provider = try await waitForSingleOutput(from: asset.mediaSelectionProviderPublisher())
        #expect(provider.characteristics.isEmpty)
    }

    @Test
    func repeatedFetch() async throws {
        let asset = AVURLAsset(url: Stream.onDemandWithOptions.url)

        let provider1 = try await waitForSingleOutput(from: asset.mediaSelectionProviderPublisher())
        #expect(!provider1.characteristics.isEmpty)

        let provider2 = try await waitForSingleOutput(from: asset.mediaSelectionProviderPublisher())
        #expect(provider2 == provider1)
    }
}
