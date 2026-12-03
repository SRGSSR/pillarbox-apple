//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import SRGDataProvider
import SRGDataProviderModel
import SwiftUI

struct SearchResultsView: View {
    @ObservedObject var model: SearchViewModel
    @EnvironmentObject private var router: Router

    var body: some View {
        ZStack {
            switch model.state {
            case .empty, .loading:
                ProgressView()
                    .accessibilityHidden(true)
            case let .loaded(medias: medias) where medias.isEmpty:
                unavailableModelView(title: "No results.", icon: "circle.slash")
            case let .loaded(medias: medias):
                loadedView(medias)
            case let .failed(error):
                unavailableModelView(title: error.localizedDescription, icon: "exclamationmark.bubble")
            }
        }
        .animation(.defaultLinear, value: model.animationValue)
        .tracked(name: "search")
    }

    @ContentBuilder
    private func loadedView(_ medias: [SRGMedia]) -> some View {
        CustomList(data: medias) { srgMedia in
            if let srgMedia {
                let media = Media(title: srgMedia.title, kind: .urn(srgMedia.urn))
                Cell(
                    size: .init(width: 520, height: 300),
                    title: constant(iOS: MediaDescription.title(for: srgMedia), tvOS: srgMedia.show?.title),
                    subtitle: constant(iOS: MediaDescription.subtitle(for: srgMedia), tvOS: srgMedia.title),
                    imageUrl: SRGDataProvider.current!.url(for: srgMedia.image, size: .large),
                    type: MediaDescription.systemImage(for: srgMedia),
                    duration: MediaDescription.duration(for: srgMedia),
                    date: MediaDescription.date(for: srgMedia),
                    style: MediaDescription.style(for: srgMedia)
                ) {
                    router.presented = .player(media: media)
                }
                .onAppear {
                    if let index = medias.firstIndex(of: srgMedia), medias.count - index < kPageSize {
                        model.loadMore()
                    }
                }
#if os(iOS)
                .swipeActions {
                    CopyActions(text: srgMedia.urn)
                    DownloadAction(media: media)
                }
                .refreshable { await model.refresh() }
#else
                .ignoresSafeArea(.all, edges: .horizontal)
#endif
            }
        }
        .scrollDismissesKeyboard(.immediately)
    }

    private func unavailableModelView(title: String, icon: String) -> some View {
        UnavailableModelView(model: model) {
            Label {
                Text(title)
            } icon: {
                Image(systemName: icon)
            }
        }
    }

    private func unavailableModelView(title: LocalizedStringResource, icon: String) -> some View {
        unavailableModelView(title: String(localized: title), icon: icon)
    }
}

#Preview {
    NavigationStack {
        SearchResultsView(model: SearchViewModel())
    }
    .environmentObject(Router())
}
