//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@_spi(StandardConnectorPrivate)
import PillarboxStandardConnector

import Testing

struct ErrorTests {
    @Test
    func httpError() {
        #expect(HttpError(statusCode: 404) != nil)
    }

    @Test
    func notHttpError() {
        #expect(HttpError(statusCode: 200) == nil)
    }
}
