//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import SRGDataProviderModel
import SwiftUI

struct ContentListsView: View {
#if os(iOS)
    @AppStorage(UserDefaults.DemoSettingKey.serverSetting.rawValue)
    private var serverSetting: ServerSetting = .production
#endif

    @StateObject private var searchModel = SearchViewModel()

    var body: some View {
        ZStack {
            if searchModel.text.isEmpty {
                CustomList {
                    content()
                }
                .tracked(name: "lists")
            }
            else {
                SearchResultsView(model: searchModel)
            }
        }
        .searchable(text: $searchModel.text)
        .searchScopes16_4($searchModel.vendor) {
            ForEach([SRGVendor.RSI, .RTR, .RTS, .SRF], id: \.self) { vendor in
                Text(vendor.name).tag(vendor)
            }
        }
#if os(iOS)
        .navigationTitle("Lists (\(serverSetting.localizedStringResource))")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarTitleMenu {
            serverSettingsMenu()
        }
#else
        .ignoresSafeArea(.all, edges: .horizontal)
#endif
    }

    @ContentBuilder
    private func content() -> some View {
        section(for: .tvTopics, image: "tv", vendors: [.RSI, .RTR, .RTS, .SRF])
        section(for: .tvLatestMedias, image: "play.tv", vendors: [.RSI, .RTR, .RTS, .SRF])
        section(for: .tvLivestreams, image: "livephoto.play", vendors: [.RSI, .RTR, .RTS, .SRF])
        section(for: .tvShows, image: "rectangle.on.rectangle.angled", vendors: [.RSI, .RTR, .RTS, .SRF])
        section(for: .liveCenterVideos, image: "sportscourt", vendors: [.RSI, .RTS, .SRF])
        section(for: .tvScheduledLivestreams, image: "globe", vendors: [.RSI, .RTR, .RTS, .SRF])
        section(for: .radioLivestreams, image: "antenna.radiowaves.left.and.right", vendors: [.RSI, .RTR, .RTS, .SRF])
        radioShows(image: "waveform")
        latestAudiosSection(image: "music.note.list")
    }

    @ContentBuilder
    private func section(for list: ContentList, image: String? = nil, vendors: [SRGVendor]) -> some View {
        let configurations = vendors.map { vendor in
            ContentList.Configuration(list: list, vendor: vendor)
        }
        section(title: list.name, image: image, configurations: configurations)
    }

    private func section(title: String, image: String? = nil, configurations: [ContentList.Configuration]) -> some View {
        CustomSection {
            ForEach(configurations) { configuration in
                CustomNavigationLink(
                    title: configuration.name,
                    destination: .contentList(configuration: configuration)
                ) {
                    Text(configuration.name)
                        .businessUnitStyle()
                }
            }
        } header: {
            HStack(spacing: constant(iOS: 10, tvOS: 20)) {
                if let image {
                    Image(systemName: image)
                }
                Text(title)
            }
            .headerStyle()
            .accessibilityElement()
            .accessibilityLabel(title)
        }
    }

    private func radioShows(image: String) -> some View {
        section(title: "Radio Shows", image: image, configurations: [
            .init(list: .radioShows(radioChannel: .RSIReteUno), vendor: .RSI),
            .init(list: .radioShows(radioChannel: .RSIReteDue), vendor: .RSI),
            .init(list: .radioShows(radioChannel: .RSIReteTre), vendor: .RSI),
            .init(list: .radioShows(radioChannel: .RTR), vendor: .RTR),
            .init(list: .radioShows(radioChannel: .RTSLaPremiere), vendor: .RTS),
            .init(list: .radioShows(radioChannel: .RTSEspace2), vendor: .RTS),
            .init(list: .radioShows(radioChannel: .RTSCouleur3), vendor: .RTS),
            .init(list: .radioShows(radioChannel: .RTSOptionMusique), vendor: .RTS),
            .init(list: .radioShows(radioChannel: .RTSPodcastsOriginaux), vendor: .RTS),
            .init(list: .radioShows(radioChannel: .SRF1), vendor: .SRF),
            .init(list: .radioShows(radioChannel: .SRF2Kultur), vendor: .SRF),
            .init(list: .radioShows(radioChannel: .SRF3), vendor: .SRF),
            .init(list: .radioShows(radioChannel: .SRF4News), vendor: .SRF),
            .init(list: .radioShows(radioChannel: .SRFMusikwelle), vendor: .SRF),
            .init(list: .radioShows(radioChannel: .SRFVirus), vendor: .SRF),
        ])
    }

    private func latestAudiosSection(image: String) -> some View {
        section(title: "Latest Audios", image: image, configurations: [
            .init(list: .radioLatestMedias(radioChannel: .RSIReteUno), vendor: .RSI),
            .init(list: .radioLatestMedias(radioChannel: .RSIReteDue), vendor: .RSI),
            .init(list: .radioLatestMedias(radioChannel: .RSIReteTre), vendor: .RSI),
            .init(list: .radioLatestMedias(radioChannel: .RTR), vendor: .RTR),
            .init(list: .radioLatestMedias(radioChannel: .RTSLaPremiere), vendor: .RTS),
            .init(list: .radioLatestMedias(radioChannel: .RTSEspace2), vendor: .RTS),
            .init(list: .radioLatestMedias(radioChannel: .RTSCouleur3), vendor: .RTS),
            .init(list: .radioLatestMedias(radioChannel: .RTSOptionMusique), vendor: .RTS),
            .init(list: .radioLatestMedias(radioChannel: .RTSPodcastsOriginaux), vendor: .RTS),
            .init(list: .radioLatestMedias(radioChannel: .SRF1), vendor: .SRF),
            .init(list: .radioLatestMedias(radioChannel: .SRF2Kultur), vendor: .SRF),
            .init(list: .radioLatestMedias(radioChannel: .SRF3), vendor: .SRF),
            .init(list: .radioLatestMedias(radioChannel: .SRF4News), vendor: .SRF),
            .init(list: .radioLatestMedias(radioChannel: .SRFMusikwelle), vendor: .SRF),
            .init(list: .radioLatestMedias(radioChannel: .SRFVirus), vendor: .SRF),
        ])
    }

#if os(iOS)
    private func serverSettingsMenu() -> some View {
        Menu {
            Picker(selection: $serverSetting) {
                ForEach(ServerSetting.allCases, id: \.self) { service in
                    Text(service.localizedStringResource).tag(service)
                }
            } label: {
                EmptyView()
            }
        } label: {
            Label("Server", systemImage: "server.rack")
        }
        .pickerStyle(.inline)
    }
#endif
}

private extension View {
    func businessUnitStyle() -> some View {
#if os(tvOS)
        frame(width: 450, height: 250, alignment: .center)
            .padding(10)
            .scaleEffect(0.5)
            .background(
                RadialGradient(
                    colors: [Color(red: 175 / 255, green: 0, blue: 29 / 255, opacity: 1), .clear],
                    center: .center,
                    startRadius: 0,
                    endRadius: 450
                )
            )
            .font(.title)
            .fontWeight(.black)
            .multilineTextAlignment(.center)
#else
        self
#endif
    }
}

#Preview {
    NavigationStack {
        ContentListsView()
    }
    .environmentObject(Router())
}
