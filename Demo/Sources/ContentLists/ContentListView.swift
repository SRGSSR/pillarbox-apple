//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import SRGDataProviderCombine
import SRGDataProviderModel
import SwiftUI

private struct LoadedView: View {
    @ObservedObject var model: ContentListViewModel
    let contents: [ContentListViewModel.Content]
    @EnvironmentObject private var router: Router

    @AppStorage(UserDefaults.DemoSettingKey.serverSetting.rawValue)
    private var serverSetting: ServerSetting = .production

    var body: some View {
        list()
#if os(iOS)
            .toolbar(content: toolbar)
            .refreshable { await model.refresh() }
#else
            .ignoresSafeArea(.all, edges: .horizontal)
#endif
    }

    @ContentBuilder
    private func list() -> some View {
        let sections = ShowSection.sections(from: contents)
        if !sections.isEmpty {
            ShowSectionList(sections: sections)
        }
        else {
            customList()
        }
    }

    private func customList() -> some View {
        CustomList(data: contents) { content in
            if let content {
                ContentCell(content: content)
                    .onAppear {
                        if let index = contents.firstIndex(of: content), contents.count - index < kPageSize {
                            model.loadMore()
                        }
                    }
            }
        }
    }

    private func medias() -> [Media] {
        contents.compactMap { content -> Media? in
            guard case let .media(media) = content else { return nil }
            return Media(
                title: media.title,
                subtitle: MediaDescription.subtitle(for: media),
                kind: .urn(media.urn, serverSetting: serverSetting)
            )
        }
    }

#if os(iOS)
    private func openPlaylist() {
        router.presented = .playlist(medias: medias())
    }

    @ContentBuilder
    private func toolbar() -> some View {
        if !medias().isEmpty {
            Button(action: openPlaylist) {
                Image(systemName: "rectangle.stack.badge.play")
            }
            .accessibilityLabel("Open as playlist")
        }
    }
#endif
}

private struct ShowSection {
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
        // Grouping preserves the order in which shows are delivered within each section.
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

private struct ShowSectionList: View {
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
            LazyVGrid(columns: (0..<3).map { _ in GridItem(.flexible()) }, spacing: 50) {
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

private struct ContentCell: View {
    let content: ContentListViewModel.Content

    @AppStorage(UserDefaults.DemoSettingKey.serverSetting.rawValue)
    private var serverSetting: ServerSetting = .production

    @EnvironmentObject private var router: Router

    var body: some View {
        switch content {
        case let .topic(topic):
            CustomNavigationLink(
                title: topic.title,
                destination: .contentList(configuration: .init(list: .latestMediasForTopic(topic), vendor: topic.vendor))
            ) {
#if os(tvOS)
                MediaCardView(
                    title: topic.title,
                    imageUrl: SRGDataProvider.current!.url(for: topic.image, size: .large)
                )
#endif
            }
#if os(iOS)
            .swipeActions { CopyActions(text: topic.urn) }
#endif
        case let .media(srgMedia):
            let title = MediaDescription.title(for: srgMedia)
            let media = Media(title: title, kind: .urn(srgMedia.urn, serverSetting: serverSetting))
            Cell(
                size: .init(width: 570, height: 350),
                title: constant(iOS: title, tvOS: srgMedia.show?.title),
                subtitle: constant(iOS: MediaDescription.subtitle(for: srgMedia), tvOS: srgMedia.title),
                imageUrl: SRGDataProvider.current!.url(for: srgMedia.image, size: .large),
                type: MediaDescription.systemImage(for: srgMedia),
                duration: MediaDescription.duration(for: srgMedia),
                date: MediaDescription.date(for: srgMedia),
                style: MediaDescription.style(for: srgMedia)
            ) {
                router.presented = .player(media: media)
            }
#if os(iOS)
            .swipeActions {
                CopyActions(text: srgMedia.urn)
                DownloadAction(media: media)
            }
#endif
        case let .show(show):
            CustomNavigationLink(
                title: show.title,
                destination: .contentList(configuration: .init(list: .latestMediasForShow(show), vendor: show.vendor))
            ) {
#if os(tvOS)
                MediaCardView(
                    title: show.title,
                    imageUrl: SRGDataProvider.current!.url(for: show.image, size: .large)
                )
#endif
            }
#if os(iOS)
            .swipeActions { CopyActions(text: show.urn) }
#endif
        }
    }
}

struct ContentListView: View {
    let configuration: ContentList.Configuration
    @StateObject private var model = ContentListViewModel()

    var body: some View {
        ZStack {
            switch model.state {
            case .loading:
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .accessibilityHidden(true)
            case let .loaded(contents: contents) where contents.isEmpty:
                UnavailableModelView(model: model) {
                    Text("No items")
                }
            case let .loaded(contents: contents):
                LoadedView(model: model, contents: contents)
            case let .failed(error):
                UnavailableModelView(model: model) {
                    Label {
                        Text(error.localizedDescription)
                    } icon: {
                        Image(systemName: "exclamationmark.bubble")
                    }
                }
            }
        }
        .animation(.defaultLinear, value: model.animationValue)
        .onAppear { model.configuration = configuration }
#if os(iOS)
        .navigationTitle(configuration.list.name)
#endif
        .tracked(name: configuration.list.pageName, levels: configuration.list.pageLevels)
    }
}

#Preview {
    NavigationStack {
        ContentListView(configuration: .init(list: .tvLatestMedias, vendor: .RTS))
    }
    .environmentObject(Router())
}
