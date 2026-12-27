//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Combine
import Foundation

extension NotificationCenter {
    // At least two names are required to avoid ambiguities with the Foundation API for a single name.
    func publisher(
        for name1: Notification.Name,
        _ name2: Notification.Name,
        _ otherNames: Notification.Name...
    ) -> AnyPublisher<Notification, Never> {
        Publishers.MergeMany(([name1, name2] + otherNames).map { publisher(for: $0) })
            .eraseToAnyPublisher()
    }
}
