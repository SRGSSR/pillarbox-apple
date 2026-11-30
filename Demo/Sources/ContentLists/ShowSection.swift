//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import SRGDataProviderModel

struct ShowSection {
    private static let wildcard = "#"

    let letter: String
    let shows: [SRGShow]

    private var isWildcard: Bool {
        letter == Self.wildcard
    }

    static func sections(from contents: [ContentListViewModel.Content]) -> [Self] {
        Dictionary(grouping: shows(from: contents), by: letter(for:))
            .map { Self(letter: $0.key, shows: $0.value) }
            .sorted { lhs, rhs in
                guard lhs.isWildcard == rhs.isWildcard else { return lhs.isWildcard }
                return lhs.letter < rhs.letter
            }
    }

    private static func shows(from contents: [ContentListViewModel.Content]) -> [SRGShow] {
        let shows = contents.compactMap { content -> SRGShow? in
            guard case let .show(show) = content else { return nil }
            return show
        }
        return shows.count == contents.count ? shows : []
    }

    private static func letter(for show: SRGShow) -> String {
        let title = show.title.folding(options: .diacriticInsensitive, locale: nil).uppercased()
        guard let character = title.first, ("A"..."Z").contains(character) else { return wildcard }
        return String(character)
    }
}
