//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

/// The user labels associated with a Commanders Act hit.
///
/// Mainly used for development-oriented purposes (for example, unit testing).
public struct CommandersActUser: Decodable, Sendable {
    /// The consistent anonymous id.
    public let consistent_anonymous_id: String
}

extension CommandersActUser {
    enum CodingKeys: String, CodingKey {
        case consistent_anonymous_id
    }
}
