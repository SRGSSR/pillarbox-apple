//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Combine
import Foundation

extension NotificationCenter {
    func publisher(for names: [Notification.Name]) -> AnyPublisher<Notification, Never> {
        Publishers.MergeMany(names.map { publisher(for: $0) })
            .eraseToAnyPublisher()
    }
}
