//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import Foundation
import Testing

struct ResumeStateTests {
    @Test
    func destroyWhenReadForSameId() {
        let id = UUID()
        let state = ResumeState(position: at(.zero), id: id)
        #expect(state.position(for: id)?.time == .zero)
        #expect(state.position(for: id)?.time == nil)
    }

    @Test
    func preserveWhenReadForDifferentId() {
        let state = ResumeState(position: at(.zero), id: UUID())
        #expect(state.position(for: UUID())?.time == nil)
    }
}
