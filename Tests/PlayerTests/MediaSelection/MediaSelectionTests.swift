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
struct MediaSelectionTests {
    @Test
    func characteristicsAndOptionsWhenEmpty() async {
        let player = Player()
        await expectAlways(player.mediaSelectionCharacteristics.isEmpty, during: .seconds(2))
        #expect(player.mediaSelectionOptions(for: .audible).isEmpty)
        #expect(player.mediaSelectionOptions(for: .legible).isEmpty)
        #expect(player.mediaSelectionOptions(for: .visual).isEmpty)
    }

    @Test
    func characteristicsAndOptionsWhenAvailable() async {
        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        await expectEventually(player.mediaSelectionCharacteristics, equals: [.audible, .legible])
        #expect(!player.mediaSelectionOptions(for: .audible).isEmpty)
        #expect(!player.mediaSelectionOptions(for: .legible).isEmpty)
        #expect(player.mediaSelectionOptions(for: .visual).isEmpty)
    }

    @Test
    func characteristicsAndOptionsWhenFailed() async {
        let player = Player(item: .simple(url: Stream.unavailable.url))
        await expectAlways(player.mediaSelectionCharacteristics.isEmpty, during: .seconds(2))
        #expect(player.mediaSelectionOptions(for: .audible).isEmpty)
        #expect(player.mediaSelectionOptions(for: .legible).isEmpty)
        #expect(player.mediaSelectionOptions(for: .visual).isEmpty)
    }

    @Test
    func characteristicsAndOptionsWhenExhausted() async {
        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        await expectEventually(!player.mediaSelectionCharacteristics.isEmpty)
        player.play()
        await expectEventually(player.mediaSelectionCharacteristics.isEmpty)
    }

    @Test
    func characteristicsAndOptionsWhenUnavailable() async {
        let player = Player(item: .simple(url: Stream.onDemandWithoutOptions.url))
        await expectAlways(player.mediaSelectionCharacteristics.isEmpty, during: .seconds(2))
        #expect(player.mediaSelectionOptions(for: .audible).isEmpty)
        #expect(player.mediaSelectionOptions(for: .legible).isEmpty)
        #expect(player.mediaSelectionOptions(for: .visual).isEmpty)
    }

    @Test
    func characteristicsAndOptionsUpdateWhenAdvancingToNextItem() async {
        let player = Player(items: [
            .simple(url: Stream.onDemandWithOptions.url),
            .simple(url: Stream.onDemandWithoutOptions.url),
        ])
        await expectEventually(!player.mediaSelectionCharacteristics.isEmpty)
        player.advanceToNextItem()
        await expectEventually(player.mediaSelectionCharacteristics.isEmpty)
    }

    @Test
    func singleAudibleOptionIsNeverReturned() async {
        let player = Player(item: .simple(url: Stream.onDemandWithSingleAudibleOption.url))
        await expectEventually(player.mediaSelectionCharacteristics, equals: [.audible])
        #expect(player.mediaSelectionOptions(for: .audible).isEmpty)
    }

    @Test
    func legibleOptionsMustNotContainForcedSubtitles() async {
        let player = Player(item: .simple(url: Stream.onDemandWithForcedAndUnforcedLegibleOptions.url))
        await expectEventually(player.mediaSelectionCharacteristics, equals: [.audible, .legible])
        #expect(player.mediaSelectionOptions(for: .legible).count == 6)
    }

    @Test
    func initialAudibleOption() async {
        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        await expectEventually(player.selectedMediaOption(for: .audible).languageIdentifier, equals: "en")
        #expect(player.currentMediaOption(for: .audible).languageIdentifier == "en")
    }

    @Test
    func initialLegibleOptionWithAlwaysOnAccessibilityDisplayType() async {
        MediaAccessibilityDisplayType.alwaysOn(languageCode: "ja").apply()

        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        await expectEventually(player.selectedMediaOption(for: .legible).languageIdentifier, equals: "ja")
        #expect(player.currentMediaOption(for: .legible).languageIdentifier == "ja")
    }

    @Test
    func initialLegibleOptionWithAutomaticAccessibilityDisplayType() async {
        MediaAccessibilityDisplayType.automatic.apply()

        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        await expectEventually(player.selectedMediaOption(for: .legible), equals: .automatic)
        #expect(player.currentMediaOption(for: .legible) == .off)
    }

    @Test
    func initialLegibleOptionWithForcedOnlyAccessibilityDisplayType() async {
        MediaAccessibilityDisplayType.forcedOnly.apply()

        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        await expectEventually(player.selectedMediaOption(for: .legible), equals: .off)
        #expect(player.currentMediaOption(for: .legible) == .off)
    }

    @Test
    func initialAudibleOptionWithoutAvailableOptions() async {
        let player = Player(item: .simple(url: Stream.onDemandWithoutOptions.url))
        await expectAlways(player.selectedMediaOption(for: .audible) == .off, during: .seconds(2))
        #expect(player.currentMediaOption(for: .audible) == .off)
    }

    @Test
    func initialLegibleOptionWithoutAvailableOptions() async {
        MediaAccessibilityDisplayType.forcedOnly.apply()

        let player = Player(item: .simple(url: Stream.onDemandWithoutOptions.url))
        await expectAlways(player.selectedMediaOption(for: .legible) == .off, during: .seconds(2))
        #expect(player.currentMediaOption(for: .legible) == .off)
    }

    @Test
    func audibleOptionUpdateWhenAdvancingToNextItem() async {
        let player = Player(items: [
            .simple(url: Stream.onDemandWithOptions.url),
            .simple(url: Stream.onDemandWithoutOptions.url),
        ])
        await expectEventually(player.selectedMediaOption(for: .audible).languageIdentifier, equals: "en")
        player.advanceToNextItem()
        await expectEventually(player.selectedMediaOption(for: .audible), equals: .off)
    }

    @Test
    func legibleOptionUpdateWhenAdvancingToNextItem() async {
        MediaAccessibilityDisplayType.alwaysOn(languageCode: "fr").apply()

        let player = Player(items: [
            .simple(url: Stream.onDemandWithOptions.url),
            .simple(url: Stream.onDemandWithoutOptions.url),
        ])
        await expectEventually(player.selectedMediaOption(for: .legible).languageIdentifier, equals: "fr")
        player.advanceToNextItem()
        await expectEventually(player.selectedMediaOption(for: .legible), equals: .off)
    }

    // When using AirPlay the receiver might offer forced subtitle selection, thus changing subtitles externally. In
    // this case the perceived selected option must be `.off`.
    @Test
    func legibleOptionStaysOffEvenIfForcedSubtitlesAreEnabledExternally() async throws {
        MediaAccessibilityDisplayType.alwaysOn(languageCode: "ja").apply()

        let player = Player(item: .simple(url: Stream.onDemandWithForcedAndUnforcedLegibleOptions.url))
        await expectEventually(!player.mediaSelectionOptions(for: .legible).isEmpty)

        let group = try #require(await self.group(for: .legible, in: player))
        let option = try #require(AVMediaSelectionGroup.mediaSelectionOptions(
            from: group.options,
            withMediaCharacteristics: [.containsOnlyForcedSubtitles]
        )
        .first { option in
            option.languageIdentifier == "ja"
        })

        // Simulates an external change using the low-level player API directly.
        player.systemPlayer.currentItem?.select(option, in: group)

        await expectEventually(player.selectedMediaOption(for: .legible), equals: .off)
    }

    @Test
    func selectAudibleOnOption() async throws {
        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        await expectEventually(!player.mediaSelectionOptions(for: .audible).isEmpty)

        let mediaOption = try #require(player.mediaSelectionOptions(for: .audible).first { option in
            option.languageIdentifier == "fr"
        })
        player.select(mediaOption: mediaOption, for: .audible)
        await expectEventually(player.selectedMediaOption(for: .audible).languageIdentifier, equals: "fr")
        #expect(player.currentMediaOption(for: .audible).languageIdentifier == "fr")
    }

    @Test
    func selectAudibleAutomaticOptionDoesNothing() async {
        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        await expectEventually(!player.mediaSelectionOptions(for: .audible).isEmpty)

        player.select(mediaOption: .automatic, for: .audible)
        await expectEventually(player.selectedMediaOption(for: .audible).languageIdentifier, equals: "en")
        #expect(player.currentMediaOption(for: .audible).languageIdentifier == "en")
    }

    @Test
    func selectAudibleOffOptionDoesNothing() async {
        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        await expectEventually(!player.mediaSelectionOptions(for: .audible).isEmpty)

        player.select(mediaOption: .off, for: .audible)
        await expectEventually(player.selectedMediaOption(for: .audible).languageIdentifier, equals: "en")
        #expect(player.currentMediaOption(for: .audible).languageIdentifier == "en")
    }

    @Test
    func selectLegibleOnOption() async throws {
        MediaAccessibilityDisplayType.forcedOnly.apply()

        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        await expectEventually(!player.mediaSelectionOptions(for: .legible).isEmpty)

        let mediaOption = try #require(player.mediaSelectionOptions(for: .legible).first { option in
            option.languageIdentifier == "ja"
        })
        player.select(mediaOption: mediaOption, for: .legible)
        await expectEventually(player.selectedMediaOption(for: .legible).languageIdentifier, equals: "ja")
        #expect(player.currentMediaOption(for: .legible).languageIdentifier == "ja")
    }

    @Test
    func selectLegibleAutomaticOption() async {
        MediaAccessibilityDisplayType.forcedOnly.apply()

        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        await expectEventually(!player.mediaSelectionOptions(for: .legible).isEmpty)

        player.select(mediaOption: .automatic, for: .legible)
        await expectEventually(player.selectedMediaOption(for: .legible), equals: .automatic)
        #expect(player.currentMediaOption(for: .legible) == .off)
    }

    @Test
    func selectLegibleOffOption() async {
        MediaAccessibilityDisplayType.automatic.apply()

        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        await expectEventually(!player.mediaSelectionOptions(for: .legible).isEmpty)

        player.select(mediaOption: .off, for: .legible)
        await expectEventually(player.selectedMediaOption(for: .legible), equals: .off)
        #expect(player.currentMediaOption(for: .legible) == .off)
    }

    @Test
    func audibleSelectionIsPreservedBetweenItems() async throws {
        MediaAccessibilityDisplayType.alwaysOn(languageCode: "en").apply()

        let player = Player(items: [
            .simple(url: Stream.onDemandWithOptions.url),
            .simple(url: Stream.onDemandWithOptions.url),
        ])
        await expectEventually(!player.mediaSelectionOptions(for: .audible).isEmpty)

        let mediaOption = try #require(player.mediaSelectionOptions(for: .audible).first { option in
            option.languageIdentifier == "fr"
        })
        player.select(mediaOption: mediaOption, for: .audible)
        await expectEventually(player.currentMediaOption(for: .audible).languageIdentifier, equals: "fr")

        player.advanceToNextItem()
        await expectEventually(player.currentMediaOption(for: .audible).languageIdentifier, equals: "fr")
    }

    @Test
    func legibleSelectionIsPreservedBetweenItems() async throws {
        MediaAccessibilityDisplayType.alwaysOn(languageCode: "en").apply()

        let player = Player(items: [
            .simple(url: Stream.onDemandWithOptions.url),
            .simple(url: Stream.onDemandWithOptions.url),
        ])
        await expectEventually(!player.mediaSelectionOptions(for: .legible).isEmpty)

        let mediaOption = try #require(player.mediaSelectionOptions(for: .legible).first { option in
            option.languageIdentifier == "fr"
        })
        player.select(mediaOption: mediaOption, for: .legible)
        await expectEventually(player.currentMediaOption(for: .legible).languageIdentifier, equals: "fr")

        player.advanceToNextItem()
        await expectEventually(player.currentMediaOption(for: .legible).languageIdentifier, equals: "fr")
    }

    @Test
    func legibleOptionSwitchFromOffToAutomatic() async {
        MediaAccessibilityDisplayType.forcedOnly.apply()

        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        await expectEventually(!player.mediaSelectionOptions(for: .legible).isEmpty)
        player.select(mediaOption: .automatic, for: .legible)

        await expectEventually(player.selectedMediaOption(for: .legible), equals: .automatic)
        #expect(player.currentMediaOption(for: .legible) == .off)
    }

    @Test
    func observabilityWhenTogglingBetweenOffAndAutomatic() async throws {
        MediaAccessibilityDisplayType.forcedOnly.apply()

        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        await expectEventually(!player.mediaSelectionOptions(for: .legible).isEmpty)

        await expectSuccess(from: player.objectWillChange.first()) {
            player.select(mediaOption: .automatic, for: .legible)
        }
        await expectSuccess(from: player.objectWillChange.first()) {
            player.select(mediaOption: .off, for: .legible)
        }
    }
}

private extension MediaSelectionTests {
    func group(for characteristic: AVMediaCharacteristic, in player: Player) async throws -> AVMediaSelectionGroup? {
        guard let item = player.systemPlayer.currentItem else { return nil }
        nonisolated(unsafe) let asset = item.asset
        return try await asset.loadMediaSelectionGroup(for: characteristic)
    }
}
