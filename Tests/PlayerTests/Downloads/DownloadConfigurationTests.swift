//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import AVFoundation
import Combine
import PillarboxExpectations
import PillarboxStreams
import Testing

#if os(iOS)
struct DownloadConfigurationTests {
    private static func legibleLanguageIdentifiersPublisher(for url: URL, configuration: DownloadConfiguration) -> AnyPublisher<[String], Never> {
        let urlAsset = AVURLAsset(url: url)
        return Publishers.CombineLatest(urlAsset.preferredMediaSelectionPublisher(), urlAsset.mediaSelectionProviderPublisher())
            .compactMap { selection, provider in
                guard let selection else { return nil }
                let downloadConfiguration = AVAssetDownloadConfiguration(asset: urlAsset, title: "title")
                configuration.apply(selection: selection, to: downloadConfiguration, using: provider)
                return downloadConfiguration.primaryContentConfiguration.mediaSelections.compactMap { selection in
                    provider.mediaSelectorProvider(for: .legible)?.selectedMediaOption(in: selection)?.languageIdentifier
                }
            }
            .eraseToAnyPublisher()
    }

    @Test
    func automaticWithoutDefaultLegibleOption() async throws {
        let identifiers = try await waitForSingleOutput(
            from: Self.legibleLanguageIdentifiersPublisher(
                for: Stream.onDemandWithOptions.url,
                configuration: .default
            )
        )
        #expect(identifiers.isEmpty)
    }

    @Test
    func automaticWithDefaultLegibleOption() async throws {
        let identifiers = try await waitForSingleOutput(
            from: Self.legibleLanguageIdentifiersPublisher(
                for: Stream.onDemandWithForcedAndUnforcedLegibleOptions.url,
                configuration: .default
            )
        )
        #expect(identifiers == ["en"])
    }

    @Test
    func legibleLanguagesWithDefaultLegibleOption() async throws {
        var configuration = DownloadConfiguration()
        configuration.setMediaSelectionPreference(.languages("fr"), for: .legible)
        let identifiers = try await waitForSingleOutput(
            from: Self.legibleLanguageIdentifiersPublisher(
                for: Stream.onDemandWithForcedAndUnforcedLegibleOptions.url,
                configuration: configuration
            )
        )
        #expect(identifiers == ["en", "fr"])
    }

    @Test
    func allLegibleWithDefaultLegibleOption() async throws {
        var configuration = DownloadConfiguration()
        configuration.setMediaSelectionPreference(.all, for: .legible)
        let identifiers = try await waitForSingleOutput(
            from: Self.legibleLanguageIdentifiersPublisher(
                for: Stream.onDemandWithForcedAndUnforcedLegibleOptions.url,
                configuration: configuration
            )
        )
        #expect(identifiers.sorted() == ["en", "es", "fr", "ja"])
    }
}
#endif
