//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Combine
import Foundation

@available(tvOS, unavailable)
@MainActor
protocol DownloadSession: AnyObject, Sendable {
    var delegate: DownloadSessionDelegate? { get set }

    nonisolated func taskPublisher(
        forId id: String,
        asset: Asset,
        configuration: DownloadConfiguration,
        metadata: PlayerMetadata
    ) -> AnyPublisher<URLSessionTask, Never>
    nonisolated func taskPublisher(matchingId id: String) -> AnyPublisher<URLSessionTask?, Never>

    nonisolated func cancelTasks(matchingId id: String)
}
