//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import SwiftUI

struct ShowSectionList: View {
    let sections: [ShowSection]

    var body: some View {
#if os(iOS)
        List(sections, id: \.letter) { section in
            Section(section.letter) {
                cells(for: section)
            }
            .sectionIndexLabel26(section.letter)
        }
        .listSectionIndexVisibility26(.visible)
#else
        ScrollView {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 50) {
                ForEach(sections, id: \.letter) { section in
                    Section {
                        cells(for: section)
                    } header: {
                        Text(section.letter)
                            .headerStyle()
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .padding(.horizontal, 50)
        }
#endif
    }

    private func cells(for section: ShowSection) -> some View {
        ForEach(section.shows, id: \.self) { show in
            ContentCell(content: .show(show))
        }
    }
}
