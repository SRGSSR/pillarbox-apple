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
