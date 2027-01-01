//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import PillarboxStreams
import Testing

struct AssetCreationTests {
    @Test
    func simpleAsset() {
        let asset = Asset.simple(url: Stream.onDemand.url)
        #expect(asset.resource == .simple(url: Stream.onDemand.url))
    }

    @Test
    func customAsset() {
        let delegate = ResourceLoaderDelegateMock()
        let asset = Asset.custom(url: Stream.onDemand.url, delegate: delegate)
        #expect(asset.resource == .custom(url: Stream.onDemand.url, delegate: delegate))
    }

    @Test
    func encryptedAsset() {
        let delegate = ContentKeySessionDelegateMock()
        let asset = Asset.encrypted(url: Stream.onDemand.url, delegate: delegate)
        #expect(asset.resource == .encrypted(url: Stream.onDemand.url, delegate: delegate))
    }
}
