//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Foundation

struct Seek: Equatable, Sendable {
    let position: Position
    let isSmooth: Bool
    let completionHandler: @Sendable (Bool) -> Void

    private let id = UUID()

    init(_ position: Position, isSmooth: Bool, completionHandler: @escaping @Sendable (Bool) -> Void) {
        self.position = position
        self.isSmooth = isSmooth
        self.completionHandler = completionHandler
    }

    static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.id == rhs.id
    }
}
