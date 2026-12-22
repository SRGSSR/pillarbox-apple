//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import Testing

struct PlayerConfigurationTests {
    @Test
    func defaultValues() {
        let configuration = PlayerConfiguration()
        #expect(configuration.allowsExternalPlayback)
        #expect(!configuration.usesExternalPlaybackWhileMirroring)
        #expect(configuration.preventsDisplaySleepDuringVideoPlayback)
        #expect(configuration.navigationMode == .smart(interval: 3))
        #expect(configuration.backwardSkipInterval == 10)
        #expect(configuration.forwardSkipInterval == 10)
        #expect(configuration.preloadedItems == 2)
        #expect(configuration.allowsConstrainedNetworkAccess)
    }

    @Test
    func customValues() {
        let configuration = PlayerConfiguration(
            allowsExternalPlayback: false,
            usesExternalPlaybackWhileMirroring: true,
            preventsDisplaySleepDuringVideoPlayback: false,
            navigationMode: .immediate,
            backwardSkipInterval: 42,
            forwardSkipInterval: 47,
            allowsConstrainedNetworkAccess: false
        )
        #expect(!configuration.allowsExternalPlayback)
        #expect(configuration.usesExternalPlaybackWhileMirroring)
        #expect(!configuration.preventsDisplaySleepDuringVideoPlayback)
        #expect(configuration.navigationMode == .immediate)
        #expect(configuration.backwardSkipInterval == 42)
        #expect(configuration.forwardSkipInterval == 47)
        #expect(!configuration.allowsConstrainedNetworkAccess)
    }
}
