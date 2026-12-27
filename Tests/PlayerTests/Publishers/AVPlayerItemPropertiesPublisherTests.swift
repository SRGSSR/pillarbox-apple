//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import AVFoundation
import PillarboxCore
import PillarboxExpectations
import PillarboxStreams
import Testing

@MainActor
struct AVPlayerItemPropertiesPublisherTests {
    private static func isLoadingRequested(for item: AVPlayerItem) -> Bool {
        let asset = item.underlyingAsset
        return asset.status(of: .minimumTimeOffsetFromLive) != .notYetLoaded
            || asset.status(of: .availableMediaCharacteristicsWithMediaSelectionOptions) != .notYetLoaded
    }

    @Test
    func assetPropertiesAreLoaded() async {
        let item = Resource.simple(url: Stream.onDemand.url).playerItem(with: .default)
        let cancellable = item.propertiesPublisher().receiveOnMainThread().sink { _ in }
        await expectEventually(Self.isLoadingRequested(for: item))
        withExtendedLifetime(cancellable) {}
    }

    @Test
    func assetPropertiesAreNotLoadedForPlaceholder() async {
        let item = Resource.loading().playerItem(with: .default)
        let cancellable = item.propertiesPublisher().receiveOnMainThread().sink { _ in }
        await expectAlways(!Self.isLoadingRequested(for: item), during: .milliseconds(500))
        withExtendedLifetime(cancellable) {}
    }
}
