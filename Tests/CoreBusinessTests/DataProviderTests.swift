//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxCoreBusiness

@_spi(StandardConnectorPrivate)
import PillarboxStandardConnector

import PillarboxExpectations
import Testing

struct DataProviderTests {
    @Test
    func existingMediaMetadata() async {
        await expectSuccess(
            from: DataProvider().mediaCompositionPublisher(forUrn: "urn:rts:video:6820736", httpHeaders: [:])
        )
    }

    @Test
    func nonExistingMediaMetadata() async {
        await expectFailure(
            HttpError(statusCode: 404),
            from: DataProvider().mediaCompositionPublisher(forUrn: "urn:rts:video:unknown", httpHeaders: [:])
        )
    }
}
