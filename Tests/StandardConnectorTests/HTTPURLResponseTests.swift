//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxStandardConnector

import Foundation
import Testing

struct HTTPURLResponseTests {
    @Test
    func fixedLocalizedStringForValidStatusCode() {
        #expect(HTTPURLResponse.fixedLocalizedString(forStatusCode: 404) == "Not found")
    }

    @Test
    func fixedLocalizedStringForInvalidStatusCode() {
        #expect(HTTPURLResponse.fixedLocalizedString(forStatusCode: 956) == "Server error")
    }

    @Test
    func networkLocalizedStringForValidKey() {
        #expect(HTTPURLResponse.coreNetworkLocalizedString(forKey: "not found") == "Not found")
    }

    @Test
    func networkLocalizedStringForInvalidKey() {
        #expect(HTTPURLResponse.coreNetworkLocalizedString(forKey: "Some key which does not exist") == "Unknown error.")
    }
}
