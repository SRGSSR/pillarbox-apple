//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import AVFoundation
import PillarboxExpectations
import PillarboxStreams
import Testing

@MainActor
struct PreferredLanguagesForMediaSelectionTests {
    @Test
    func audibleOptionMatchesAvailablePreferredLanguage() async {
        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        player.setMediaSelectionPreference(.on(languages: "fr"), for: .audible)
        await expectEventually(player.selectedMediaOption(for: .audible).languageIdentifier, equals: "fr")
    }

    @Test
    func legibleOptionMatchesAvailablePreferredLanguage() async {
        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        player.setMediaSelectionPreference(.on(languages: "fr"), for: .legible)
        await expectEventually(player.selectedMediaOption(for: .legible).languageIdentifier, equals: "fr")
    }

    @Test
    func audibleOptionIgnoresInvalidPreferredLanguage() async {
        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        player.setMediaSelectionPreference(.on(languages: "xy"), for: .audible)
        await expectAlways(player.currentMediaOption(for: .audible).languageIdentifier != "xy", during: .seconds(2))
    }

    @Test
    func legibleOptionIgnoresInvalidPreferredLanguage() async {
        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        player.setMediaSelectionPreference(.on(languages: "xy"), for: .legible)
        await expectAlways(player.currentMediaOption(for: .legible).languageIdentifier != "xy", during: .seconds(2))
    }

    @Test
    func audibleOptionIgnoresUnsupportedPreferredLanguage() async {
        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        player.setMediaSelectionPreference(.on(languages: "it"), for: .audible)
        await expectAlways(player.currentMediaOption(for: .audible).languageIdentifier != "it", during: .seconds(2))
    }

    @Test
    func legibleOptionIgnoresUnsupportedPreferredLanguage() async {
        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        player.setMediaSelectionPreference(.on(languages: "it"), for: .legible)
        await expectAlways(player.currentMediaOption(for: .legible).languageIdentifier != "it", during: .seconds(2))
    }

    @Test
    func preferredAudibleLanguageOverrideSelection() async throws {
        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        await expectEventually(!player.mediaSelectionOptions(for: .audible).isEmpty)

        let mediaOption = try #require(player.mediaSelectionOptions(for: .audible).first { option in
            option.languageIdentifier == "fr"
        })
        player.select(mediaOption: mediaOption, for: .audible)

        player.setMediaSelectionPreference(.on(languages: "en"), for: .audible)
        await expectEventually(player.currentMediaOption(for: .audible).languageIdentifier, equals: "en")
    }

    @Test
    func preferredLegibleLanguageOverrideSelection() async throws {
        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        await expectEventually(!player.mediaSelectionOptions(for: .legible).isEmpty)

        let mediaOption = try #require(player.mediaSelectionOptions(for: .legible).first { option in
            option.languageIdentifier == "ja"
        })
        player.select(mediaOption: mediaOption, for: .legible)

        player.setMediaSelectionPreference(.on(languages: "fr"), for: .legible)
        await expectEventually(player.currentMediaOption(for: .legible).languageIdentifier, equals: "fr")
    }

    @Test
    func preferredAudibleLanguageIsPreservedBetweenItems() async {
        let player = Player(items: [
            .simple(url: Stream.onDemandWithOptions.url),
            .simple(url: Stream.onDemandWithOptions.url),
        ])
        player.setMediaSelectionPreference(.on(languages: "fr"), for: .audible)
        await expectEventually(player.currentMediaOption(for: .audible).languageIdentifier, equals: "fr")

        player.advanceToNextItem()
        await expectEventually(player.currentMediaOption(for: .audible).languageIdentifier, equals: "fr")
    }

    @Test
    func preferredLegibleLanguageIsPreservedBetweenItems() async {
        let player = Player(items: [
            .simple(url: Stream.onDemandWithOptions.url),
            .simple(url: Stream.onDemandWithOptions.url),
        ])
        player.setMediaSelectionPreference(.on(languages: "fr"), for: .legible)
        await expectEventually(player.currentMediaOption(for: .legible).languageIdentifier, equals: "fr")

        player.advanceToNextItem()
        await expectEventually(player.currentMediaOption(for: .legible).languageIdentifier, equals: "fr")
    }

    @Test
    func preferredLegibleLanguageAcrossItems() async {
        let player = Player(items: [
            .simple(url: Stream.onDemandWithOptions.url),
            .simple(url: Stream.onDemandWithManyLegibleAndAudibleOptions.url),
        ])

        player.setMediaSelectionPreference(.on(languages: "en"), for: .legible)
        await expectEventually(player.currentMediaOption(for: .legible).languageIdentifier, equals: "en")

        player.advanceToNextItem()
        await expectEventually(player.currentMediaOption(for: .legible).languageIdentifier, equals: "en")

        player.setMediaSelectionPreference(.on(languages: "it"), for: .legible)
        await expectEventually(player.currentMediaOption(for: .legible).languageIdentifier, equals: "it")

        player.returnToPreviousItem()
        await expectEventually(player.currentMediaOption(for: .legible), equals: .off)
    }

    @Test
    func emptyAudibleMediaSelection() async {
        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        player.setMediaSelectionPreference(.on(languages: "fr"), for: .audible)
        await expectEventually(player.currentMediaOption(for: .audible).languageIdentifier, equals: "fr")
        player.setMediaSelectionPreference(.off, for: .audible)
        await expectEventually(player.currentMediaOption(for: .audible).languageIdentifier, equals: "en")
    }

    @Test
    func emptyLegibleMediaSelection() async {
        MediaAccessibilityDisplayType.alwaysOn(languageCode: "ja").apply()

        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        player.setMediaSelectionPreference(.on(languages: "fr"), for: .legible)
        await expectEventually(player.currentMediaOption(for: .legible).languageIdentifier, equals: "fr")
        player.setMediaSelectionPreference(.off, for: .legible)
        await expectEventually(player.currentMediaOption(for: .legible), equals: .off)
    }

    @Test
    func selectLegibleOffOptionWithPreferredLanguage() async {
        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        await expectEventually(!player.mediaSelectionOptions(for: .legible).isEmpty)

        player.setMediaSelectionPreference(.on(languages: "en"), for: .legible)
        await expectEventually(player.currentMediaOption(for: .legible).languageIdentifier, equals: "en")

        player.select(mediaOption: .off, for: .legible)
        await expectEventually(player.selectedMediaOption(for: .legible), equals: .off)
    }

    @Test
    func selectLegibleAutomaticOptionWithPreferredLanguage() async {
        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        await expectEventually(!player.mediaSelectionOptions(for: .legible).isEmpty)

        player.setMediaSelectionPreference(.on(languages: "en"), for: .legible)
        await expectEventually(player.currentMediaOption(for: .legible).languageIdentifier, equals: "en")

        player.select(mediaOption: .automatic, for: .legible)
        await expectEventually(player.selectedMediaOption(for: .legible), equals: .automatic)
    }

    @Test
    func selectLegibleOffOptionWithEmptyLanguages() async {
        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        await expectEventually(!player.mediaSelectionOptions(for: .legible).isEmpty)

        player.setMediaSelectionPreference(.off, for: .legible)
        await expectEventually(player.currentMediaOption(for: .legible), equals: .off)

        player.select(mediaOption: .off, for: .legible)
        await expectEventually(player.selectedMediaOption(for: .legible), equals: .off)
    }

    @Test
    func selectLegibleOptionWithEmptyLanguages() async throws {
        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        await expectEventually(!player.mediaSelectionOptions(for: .legible).isEmpty)

        player.setMediaSelectionPreference(.off, for: .legible)
        await expectEventually(player.currentMediaOption(for: .legible), equals: .off)

        await expectEventually(!player.mediaSelectionOptions(for: .legible).isEmpty)
        let mediaOption = try #require(player.mediaSelectionOptions(for: .legible).first { option in
            option.languageIdentifier == "fr"
        })
        player.select(mediaOption: mediaOption, for: .legible)
        await expectEventually(player.selectedMediaOption(for: .legible).languageIdentifier, equals: "fr")
    }

    @Test
    func selectLegibleAutomaticOptionWithEmptyLegibleLanguages() async {
        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        await expectEventually(!player.mediaSelectionOptions(for: .legible).isEmpty)

        player.setMediaSelectionPreference(.off, for: .legible)
        await expectEventually(player.currentMediaOption(for: .legible), equals: .off)

        player.select(mediaOption: .automatic, for: .legible)
        await expectEventually(player.selectedMediaOption(for: .legible), equals: .automatic)
    }

    @Test
    func selectLegibleAutomaticOptionWithEmptyAudibleAndLegibleLanguages() async {
        MediaAccessibilityDisplayType.alwaysOn(languageCode: "ja").apply()

        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        await expectEventually(!player.mediaSelectionOptions(for: .legible).isEmpty)

        player.setMediaSelectionPreference(.off, for: .audible)
        player.setMediaSelectionPreference(.off, for: .legible)
        await expectEventually(player.currentMediaOption(for: .legible), equals: .off)

        player.select(mediaOption: .automatic, for: .legible)
        await expectEventually(player.selectedMediaOption(for: .legible), equals: .automatic)
        await expectEventually(player.currentMediaOption(for: .legible).languageIdentifier != "ja", timeout: .seconds(1))
    }

    @Test
    func automaticAudibleMediaSelection() async {
        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        player.setMediaSelectionPreference(.on(languages: "fr"), for: .audible)
        await expectEventually(player.currentMediaOption(for: .audible).languageIdentifier, equals: "fr")
        player.setMediaSelectionPreference(.automatic, for: .audible)
        await expectEventually(player.currentMediaOption(for: .audible).languageIdentifier, equals: "en")
    }

    @Test
    func automaticLegibleMediaSelection() async {
        MediaAccessibilityDisplayType.alwaysOn(languageCode: "ja").apply()

        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        player.setMediaSelectionPreference(.on(languages: "fr"), for: .legible)
        await expectEventually(player.currentMediaOption(for: .legible).languageIdentifier, equals: "fr")
        player.setMediaSelectionPreference(.automatic, for: .legible)
        await expectEventually(player.currentMediaOption(for: .legible).languageIdentifier, equals: "ja")
    }
}
