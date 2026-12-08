//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import SRGDataProviderModel
import SwiftUI

struct ContentView: View {
    @AppStorage(UserDefaults.DemoSettingKey.vendor.rawValue)
    private var vendor: SRGVendor = .RTS

    @AppStorage(UserDefaults.DemoSettingKey.serverSetting.rawValue)
    private var serverSetting: ServerSetting = .production

    @StateObject private var searchModel = SearchViewModel()

    var body: some View {
        ZStack {
            if searchModel.text.isEmpty {
                lists()
                    .animation(.default, value: vendor)
            }
            else {
                SearchResultsView(model: searchModel)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .searchable(text: $searchModel.text)
        .tracked(name: "lists")
#if os(iOS)
        .navigationTitle(Text(verbatim: "\(vendor.name) (\(String(localized: serverSetting.localizedStringResource)))"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbarTitleMenu {
            vendorPicker()
            serverPicker()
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

    private func serverOptions() -> some View {
        ForEach(ServerSetting.allCases, id: \.self) { server in
            Text(server.localizedStringResource).tag(server)
        }
    }

#if os(iOS)
    private func vendorPicker() -> some View {
        Picker("Business Unit", selection: $vendor) {
            vendorOptions()
        }
        .pickerStyle(.inline)
    }

    private func serverPicker() -> some View {
        Menu {
            Picker(selection: $serverSetting) {
                serverOptions()
            } label: {
                EmptyView()
            }
        } label: {
            Label("Server", systemImage: "server.rack")
        }
        .pickerStyle(.inline)
    }
#else
    private func settingsMenus() -> some View {
        HStack(spacing: 40) {
            PickerMenu("Business Unit", selection: $vendor) {
                vendorOptions()
            }
            PickerMenu("Server", selection: $serverSetting) {
                serverOptions()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 50)
    }
#endif

    private func lists() -> some View {
#if os(iOS)
        List {
            sections()
        }
#else
        ScrollView {
            settingsMenus()
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 50) {
                sections()
            }
            .padding(.horizontal, 50)
        }
#endif
    }

    @ContentBuilder
    private func sections() -> some View {
        section("On-demand Video", image: "play.rectangle", kind: .onDemand)
        section("Livestreams", image: "dot.radiowaves.left.and.right", kind: .livestreams)
        section("Latest Audios", image: "headphones", kind: .latestAudios)
        section("Radio Shows", image: "radio", kind: .radioShows)
    }

    private func section(_ title: LocalizedStringResource, image: String, kind: ContentList.Kind) -> some View {
        Section {
            ForEach(configurations(matching: kind)) { configuration in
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

    private func configurations(matching kind: ContentList.Kind) -> [ContentList.Configuration] {
        ContentList.Configuration.configurations(for: vendor).filter { $0.list.kind == kind }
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
        ContentView()
    }
    .environmentObject(Router())
}
