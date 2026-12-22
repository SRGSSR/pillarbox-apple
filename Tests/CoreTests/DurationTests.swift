//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxCore

import Testing

struct DurationTests {
    @Test
    func timeInterval() {
        let duration = Duration(secondsComponent: 2, attosecondsComponent: Int64(6e17))
        #expect(duration.timeInterval() == 2.6)
    }
}
