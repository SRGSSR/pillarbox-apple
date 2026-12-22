//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import Testing

struct ItemErrorTests {
    @Test
    func noInnerComment() {
        #expect(ItemError.innerComment(from: "The internet connection appears to be offline") == "The internet connection appears to be offline")
    }

    @Test
    func innerComment() {
        #expect(ItemError.innerComment(
            from: "The operation couldn’t be completed. (CoreBusiness.DataError error 1 - This content is not available anymore.)"
        ) == "This content is not available anymore.")

        #expect(ItemError.innerComment(
            from: "The operation couldn’t be completed. (CoreBusiness.DataError error 1 - Not found)"
        ) == "Not found")

        #expect(ItemError.innerComment(
            from: "The operation couldn't be completed. (CoreMediaErrorDomain error -16839 - Unable to get playlist before long download timer.)"
        ) == "Unable to get playlist before long download timer.")

        #expect(ItemError.innerComment(
            from: "L’opération n’a pas pu s’achever. (CoreBusiness.DataError erreur 1 - Ce contenu n'est plus disponible.)"
        ) == "Ce contenu n'est plus disponible.")
    }

    @Test
    func nestedInnerComments() {
        #expect(ItemError.innerComment(
            from: """
            The operation couldn’t be completed. (CoreMediaErrorDomain error -12660 - The operation couldn’t be completed. \
            (CoreMediaErrorDomain error -12660 - HTTP 403: Forbidden))
            """
        ) == "HTTP 403: Forbidden")
    }
}
