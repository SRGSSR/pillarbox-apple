//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

enum PlaybackSpeedUpdate: Equatable, Sendable {
    case value(Float)
    case range(ClosedRange<Float>?)
}
