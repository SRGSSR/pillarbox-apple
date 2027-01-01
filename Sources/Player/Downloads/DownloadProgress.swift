//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@available(tvOS, unavailable)
enum DownloadProgress: Sendable {
    case estimate(Double)
    case actual(DownloadSessionTaskProperties)
}
