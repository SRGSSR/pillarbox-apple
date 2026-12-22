//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Combine
import PillarboxCore

/// An asset loader that retrieves metadata with an asynchronous method.
///
/// Implement this protocol instead of ``AssetLoader`` when metadata is retrieved once with async/await. If metadata must
/// be updated during playback, implement ``AssetLoader/metadataPublisher(for:)`` instead.
public protocol AsyncAssetLoader: AssetLoader, SendableMetatype where Input: Sendable, Metadata: Sendable {
    /// Retrieves metadata for the asset associated with the given input.
    ///
    /// - Parameter input: The input that identifies the asset.
    /// - Returns: The metadata associated with the given input.
    ///
    /// > Important: This method is not called on the main actor. Its task is canceled when the metadata is not needed
    ///   anymore.
    static func metadata(for input: Input) async throws -> Metadata
}

public extension AsyncAssetLoader {
    /// Default implementation. Delivers the result of ``AsyncAssetLoader/metadata(for:)``.
    static func metadataPublisher(for input: Input) -> AnyPublisher<Metadata, any Error> {
        AsyncPublisher { () async throws(any Error) -> Metadata in
            try await metadata(for: input)
        }
        .eraseToAnyPublisher()
    }
}
