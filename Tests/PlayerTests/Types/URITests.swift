//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import Foundation
import Testing

struct URITests {
    @Test
    func dataUri() {
        #expect(URI.dataUri(for: Data(repeating: 1, count: 16)) == "data:application/octet-stream;base64,AQEBAQEBAQEBAQEBAQEBAQ==")
    }
}
