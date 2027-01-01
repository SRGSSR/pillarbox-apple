//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import Foundation
import Testing

private enum EnumError: LocalizedError {
    case someError

    var errorDescription: String? {
        "Enum error description"
    }

    var failureReason: String? {
        "Enum failure reason"
    }

    var recoverySuggestion: String? {
        "Enum recovery suggestion"
    }

    var helpAnchor: String? {
        "Enum help anchor"
    }
}

struct ErrorsTests {
    @Test
    func nsErrorFromNSError() {
        let error = NSError(domain: "domain", code: 1012, userInfo: [
            NSLocalizedDescriptionKey: "Error description",
            NSLocalizedFailureReasonErrorKey: "Failure reason",
            NSUnderlyingErrorKey: NSError(domain: "inner.domain", code: 2024),
        ])
        #expect(NSError.error(from: error) == error)
    }

    @Test
    func nsErrorFromSwiftError() throws {
        let error = try #require(NSError.error(from: EnumError.someError))
        #expect(error.localizedDescription == "Enum error description")
        #expect(error.localizedFailureReason == "Enum failure reason")
        #expect(error.localizedRecoverySuggestion == "Enum recovery suggestion")
        #expect(error.helpAnchor == "Enum help anchor")
    }
}
