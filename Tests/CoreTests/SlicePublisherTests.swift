//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxCore

import Combine
import PillarboxExpectations
import Testing

private struct Person: Equatable {
    let firstName: String
    let lastName: String
}

struct SlicePublisherTests {
    @Test
    func delivery() async {
        let publisher = [
            Person(firstName: "Jane", lastName: "Doe"),
            Person(firstName: "Jane", lastName: "Smith"),
            Person(firstName: "John", lastName: "Bridges"),
        ].publisher.slice(at: \.firstName)
        await expectAtLeastEqualPublished(values: ["Jane", "John"], from: publisher)
    }
}
