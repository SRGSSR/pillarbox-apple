//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Foundation

struct MediaCompositionResponse: Sendable {
    let mediaComposition: MediaComposition
    let data: Data
    let response: URLResponse
}
