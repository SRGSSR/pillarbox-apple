//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import SRGDataProvider
import SwiftUI

struct ContentCell: View {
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
