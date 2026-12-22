//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Combine
import Foundation
import os

enum MetricHitListener {
    private static let sessionIdentifier = OSAllocatedUnfairLock<String?>(initialState: nil)

    static func captureMetricHits(
        isolation: isolated (any Actor)? = #isolation,
        perform: (AnyPublisher<Encodable, Never>) async -> Void
    ) async {
        await captureHits(perform: perform) { identifier in
            MetricHitInterceptor.publisher(for: identifier)
        }
    }

    private static func captureHits<P>(
        isolation: isolated (any Actor)? = #isolation,
        perform: (P) async -> Void,
        using publisher: (String) -> P
    ) async where P: Publisher, P.Failure == Never {
        assert(sessionIdentifier.withLock(\.self) == nil, "Multiple captures are not supported")

        let identifier = UUID().uuidString
        sessionIdentifier.withLock { $0 = identifier }
        defer {
            sessionIdentifier.withLock { $0 = nil }
        }

        await perform(publisher(identifier))
    }

    static func capture(_ payload: Encodable) {
        guard let sessionIdentifier = sessionIdentifier.withLock(\.self) else { return }
        NotificationCenter.default.post(name: .didSendMetricRequest, object: self, userInfo: [
            MetricRequestInfoKey.identifier: sessionIdentifier,
            MetricRequestInfoKey.payload: payload,
        ])
    }
}
