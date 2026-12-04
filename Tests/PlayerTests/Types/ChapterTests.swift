//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import CoreMedia
import Nimble

final class ChapterTests: TestCase {
    func testInvalidTimeRange() {
        let chapter = Chapter(timeRange: .init(start: .init(value: 10, timescale: 1), end: .init(value: 5, timescale: 1)))
        expect(chapter.timeRange).to(equal(.zero))
    }
}
