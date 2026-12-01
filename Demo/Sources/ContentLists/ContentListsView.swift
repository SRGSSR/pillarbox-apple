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

    private var configurations: [ContentList.Configuration] {
        ContentList.Configuration.configurations(for: searchModel.vendor)
    }

    var body: some View {
        ZStack {
            if searchModel.text.isEmpty {
                lists()
                    .animation(.default, value: searchModel.vendor)
                    .tracked(name: "lists")
            }
            else {
                SearchResultsView(model: searchModel)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .searchable(text: $searchModel.text)
#if os(iOS)
        .safeAreaInset(edge: .top) {
            vendorPicker()
        }
#else
        .searchScopes16_4($searchModel.vendor) {
            vendorOptions()
        }
#endif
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

    private func vendorOptions() -> some View {
        ForEach([SRGVendor.RSI, .RTR, .RTS, .SRF], id: \.self) { vendor in
            Text(vendor.name).tag(vendor)
        }
    }

#if os(iOS)
    // Search scopes are only displayed while searching, so a picker is used instead to keep them always visible.
    private func vendorPicker() -> some View {
        Picker("Business Unit", selection: $searchModel.vendor) {
            vendorOptions()
        }
        .pickerStyle(.segmented)
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(.bar)
    }
#endif

    private func lists() -> some View {
#if os(iOS)
        List {
            sections()
        }
#else
        ScrollView {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 50) {
                sections()
            }
            .padding(.horizontal, 50)
        }
#endif
    }

    @ContentBuilder
    private func sections() -> some View {
        section("On-demand Video", image: "play.rectangle", lists: [.tvTopics, .tvLatestMedias, .tvShows])
        section(
            "Livestreams",
            image: "dot.radiowaves.left.and.right",
            lists: [.tvLivestreams, .radioLivestreams, .liveCenterVideos, .tvScheduledLivestreams]
        )
        section("Latest Audios", image: "headphones", configurations: configurations.filter(\.list.isRadioLatestMedias))
        section("Radio Shows", image: "radio", configurations: configurations.filter(\.list.isRadioShows))
    }

    private func section(_ title: LocalizedStringResource, image: String, lists: [ContentList]) -> some View {
        let configurations = lists.flatMap { list in
            configurations.filter { $0.list == list }
        }
        return section(title, image: image, configurations: configurations)
    }

    private func section(
        _ title: LocalizedStringResource,
        image: String,
        configurations: [ContentList.Configuration]
    ) -> some View {
        Section {
            ForEach(configurations) { configuration in
                cell(for: configuration)
            }
        } header: {
            Label(title, systemImage: image)
                .headerStyle()
#if os(tvOS)
                .frame(maxWidth: .infinity, alignment: .leading)
#endif
        }
    }

    private func cell(for configuration: ContentList.Configuration) -> some View {
        CustomNavigationLink(title: configuration.list.name, destination: .contentList(configuration: configuration)) {
            Text(configuration.list.name)
                .cardStyle()
        }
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

private extension ContentList.Configuration {
    private static let configurations = listConfigurations + radioConfigurations

    private static let listConfigurations: [Self] = {
        let allVendors: [SRGVendor] = [.RSI, .RTR, .RTS, .SRF]
        let lists: [(ContentList, [SRGVendor])] = [
            (.tvTopics, allVendors),
            (.tvLatestMedias, allVendors),
            (.tvLivestreams, allVendors),
            (.tvShows, allVendors),
            (.liveCenterVideos, [.RSI, .RTS, .SRF]),
            (.tvScheduledLivestreams, allVendors),
            (.radioLivestreams, allVendors),
        ]
        return lists.flatMap { list, vendors in
            vendors.map { Self(list: list, vendor: $0) }
        }
    }()

    private static let radioConfigurations: [Self] = {
        let radioChannels: [(RadioChannel, SRGVendor)] = [
            (.RSIReteUno, .RSI),
            (.RSIReteDue, .RSI),
            (.RSIReteTre, .RSI),
            (.RTR, .RTR),
            (.RTSLaPremiere, .RTS),
            (.RTSEspace2, .RTS),
            (.RTSCouleur3, .RTS),
            (.RTSOptionMusique, .RTS),
            (.RTSPodcastsOriginaux, .RTS),
            (.SRF1, .SRF),
            (.SRF2Kultur, .SRF),
            (.SRF3, .SRF),
            (.SRF4News, .SRF),
            (.SRFMusikwelle, .SRF),
            (.SRFVirus, .SRF),
        ]
        return radioChannels.map { Self(list: .radioShows(radioChannel: $0), vendor: $1) }
            + radioChannels.map { Self(list: .radioLatestMedias(radioChannel: $0), vendor: $1) }
    }()

    static func configurations(for vendor: SRGVendor) -> [Self] {
        configurations.filter { $0.vendor == vendor }
    }
}

private extension ContentList {
    var isRadioShows: Bool {
        if case .radioShows = self {
            return true
        }
        return false
    }

    var isRadioLatestMedias: Bool {
        if case .radioLatestMedias = self {
            return true
        }
        return false
    }
}

private extension View {
    func cardStyle() -> some View {
#if os(tvOS)
        frame(width: 450, height: 250, alignment: .center)
            .padding(10)
            .background(
                RadialGradient(
                    colors: [Color(red: 175 / 255, green: 0, blue: 29 / 255, opacity: 1), .clear],
                    center: .center,
                    startRadius: 0,
                    endRadius: 450
                )
            )
            .font(.headline)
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
