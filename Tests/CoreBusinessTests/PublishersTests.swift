//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@_spi(StandardConnectorPrivate)
import PillarboxStandardConnector

import Foundation
import PillarboxExpectations
import Testing

struct PublishersTests {
    @Test
    func httpError() async {
        await expectFailure(
            HttpError(statusCode: 404),
            from: URLSession(configuration: .default).dataTaskPublisher(for: URL(string: "http://localhost:8123/not_found")!)
                .mapHttpErrors()
        )
    }
}
