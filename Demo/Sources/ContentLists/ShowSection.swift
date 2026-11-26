//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import SRGDataProviderModel

struct ShowSection {
    private static let otherLetter = "#"

    let letter: String
    let shows: [SRGShow]

    private var isOther: Bool {
        letter == Self.otherLetter
    }

    static func sections(from contents: [ContentListViewModel.Content]) -> [Self] {
        let shows = contents.compactMap { content -> SRGShow? in
            guard case let .show(show) = content else { return nil }
            return show
        }
        guard shows.count == contents.count else { return [] }
        return Dictionary(grouping: shows, by: letter(for:))
            .map { Self(letter: $0.key, shows: $0.value) }
            .sorted { lhs, rhs in
                guard lhs.isOther == rhs.isOther else { return rhs.isOther }
                return lhs.letter < rhs.letter
            }
    }

    private static func letter(for show: SRGShow) -> String {
        let title = show.title.folding(options: .diacriticInsensitive, locale: nil).uppercased()
        guard let character = title.first, ("A"..."Z").contains(character) else { return otherLetter }
        return String(character)
    }
}
