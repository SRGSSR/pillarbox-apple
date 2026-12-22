//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import AVFoundation
import Nimble
import PillarboxCircumspect
import PillarboxCore
import PillarboxStreams

@MainActor
final class MediaSelectionTests: TestCase {
    func testCharacteristicsAndOptionsWhenEmpty() {
        let player = Player()
        expect(player.mediaSelectionCharacteristics).toAlways(beEmpty(), until: .seconds(2))
        expect(player.mediaSelectionOptions(for: .audible)).to(beEmpty())
        expect(player.mediaSelectionOptions(for: .legible)).to(beEmpty())
        expect(player.mediaSelectionOptions(for: .visual)).to(beEmpty())
    }

    func testCharacteristicsAndOptionsWhenAvailable() {
        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        expect(player.mediaSelectionCharacteristics).toEventually(equal([.audible, .legible]))
        expect(player.mediaSelectionOptions(for: .audible)).notTo(beEmpty())
        expect(player.mediaSelectionOptions(for: .legible)).notTo(beEmpty())
        expect(player.mediaSelectionOptions(for: .visual)).to(beEmpty())
    }

    func testCharacteristicsAndOptionsWhenFailed() {
        let player = Player(item: .simple(url: Stream.unavailable.url))
        expect(player.mediaSelectionCharacteristics).toAlways(beEmpty(), until: .seconds(2))
        expect(player.mediaSelectionOptions(for: .audible)).to(beEmpty())
        expect(player.mediaSelectionOptions(for: .legible)).to(beEmpty())
        expect(player.mediaSelectionOptions(for: .visual)).to(beEmpty())
    }

    func testCharacteristicsAndOptionsWhenExhausted() {
        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        expect(player.mediaSelectionCharacteristics).toEventuallyNot(beEmpty())
        player.play()
        expect(player.mediaSelectionCharacteristics).toEventually(beEmpty())
    }

    func testCharacteristicsAndOptionsWhenUnavailable() {
        let player = Player(item: .simple(url: Stream.onDemandWithoutOptions.url))
        expect(player.mediaSelectionCharacteristics).toAlways(beEmpty(), until: .seconds(2))
        expect(player.mediaSelectionOptions(for: .audible)).to(beEmpty())
        expect(player.mediaSelectionOptions(for: .legible)).to(beEmpty())
        expect(player.mediaSelectionOptions(for: .visual)).to(beEmpty())
    }

    func testCharacteristicsAndOptionsUpdateWhenAdvancingToNextItem() {
        let player = Player(items: [
            .simple(url: Stream.onDemandWithOptions.url),
            .simple(url: Stream.onDemandWithoutOptions.url),
        ])
        expect(player.mediaSelectionCharacteristics).toEventuallyNot(beEmpty())
        player.advanceToNextItem()
        expect(player.mediaSelectionCharacteristics).toEventually(beEmpty())
    }

    func testSingleAudibleOptionIsNeverReturned() {
        let player = Player(item: .simple(url: Stream.onDemandWithSingleAudibleOption.url))
        expect(player.mediaSelectionCharacteristics).toEventually(equal([.audible]))
        expect(player.mediaSelectionOptions(for: .audible)).to(beEmpty())
    }

    func testLegibleOptionsMustNotContainForcedSubtitles() {
        let player = Player(item: .simple(url: Stream.onDemandWithForcedAndUnforcedLegibleOptions.url))
        expect(player.mediaSelectionCharacteristics).toEventually(equal([.audible, .legible]))
        expect(player.mediaSelectionOptions(for: .legible)).to(haveCount(6))
    }

    func testInitialAudibleOption() {
        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        expect(player.selectedMediaOption(for: .audible)).toEventually(haveLanguageIdentifier("en"))
        expect(player.currentMediaOption(for: .audible)).to(haveLanguageIdentifier("en"))
    }

    func testInitialLegibleOptionWithAlwaysOnAccessibilityDisplayType() {
        MediaAccessibilityDisplayType.alwaysOn(languageCode: "ja").apply()

        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        expect(player.selectedMediaOption(for: .legible)).toEventually(haveLanguageIdentifier("ja"))
        expect(player.currentMediaOption(for: .legible)).to(haveLanguageIdentifier("ja"))
    }

    func testInitialLegibleOptionWithAutomaticAccessibilityDisplayType() {
        MediaAccessibilityDisplayType.automatic.apply()

        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        expect(player.selectedMediaOption(for: .legible)).toEventually(equal(.automatic))
        expect(player.currentMediaOption(for: .legible)).to(equal(.off))
    }

    func testInitialLegibleOptionWithForcedOnlyAccessibilityDisplayType() {
        MediaAccessibilityDisplayType.forcedOnly.apply()

        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        expect(player.selectedMediaOption(for: .legible)).toEventually(equal(.off))
        expect(player.currentMediaOption(for: .legible)).to(equal(.off))
    }

    func testInitialAudibleOptionWithoutAvailableOptions() {
        let player = Player(item: .simple(url: Stream.onDemandWithoutOptions.url))
        expect(player.selectedMediaOption(for: .audible)).toAlways(equal(.off), until: .seconds(2))
        expect(player.currentMediaOption(for: .audible)).to(equal(.off))
    }

    func testInitialLegibleOptionWithoutAvailableOptions() {
        MediaAccessibilityDisplayType.forcedOnly.apply()

        let player = Player(item: .simple(url: Stream.onDemandWithoutOptions.url))
        expect(player.selectedMediaOption(for: .legible)).toAlways(equal(.off), until: .seconds(2))
        expect(player.currentMediaOption(for: .legible)).to(equal(.off))
    }

    func testAudibleOptionUpdateWhenAdvancingToNextItem() {
        let player = Player(items: [
            .simple(url: Stream.onDemandWithOptions.url),
            .simple(url: Stream.onDemandWithoutOptions.url),
        ])
        expect(player.selectedMediaOption(for: .audible)).toEventually(haveLanguageIdentifier("en"))
        player.advanceToNextItem()
        expect(player.selectedMediaOption(for: .audible)).toEventually(equal(.off))
    }

    func testLegibleOptionUpdateWhenAdvancingToNextItem() {
        MediaAccessibilityDisplayType.alwaysOn(languageCode: "fr").apply()

        let player = Player(items: [
            .simple(url: Stream.onDemandWithOptions.url),
            .simple(url: Stream.onDemandWithoutOptions.url),
        ])
        expect(player.selectedMediaOption(for: .legible)).toEventually(haveLanguageIdentifier("fr"))
        player.advanceToNextItem()
        expect(player.selectedMediaOption(for: .legible)).toEventually(equal(.off))
    }

    // When using AirPlay the receiver might offer forced subtitle selection, thus changing subtitles externally. In
    // this case the perceived selected option must be `.off`.
    func testLegibleOptionStaysOffEvenIfForcedSubtitlesAreEnabledExternally() throws {
        MediaAccessibilityDisplayType.alwaysOn(languageCode: "ja").apply()

        let player = Player(item: .simple(url: Stream.onDemandWithForcedAndUnforcedLegibleOptions.url))
        expect(player.mediaSelectionOptions(for: .legible)).toEventuallyNot(beEmpty())

        let group = try unwrap(try self.group(for: .legible, in: player))
        let option = try unwrap(AVMediaSelectionGroup.mediaSelectionOptions(
            from: group.options,
            withMediaCharacteristics: [.containsOnlyForcedSubtitles]
        )
        .first { option in
            option.languageIdentifier == "ja"
        })

        // Simulates an external change using the low-level player API directly.
        player.systemPlayer.currentItem?.select(option, in: group)

        expect(player.selectedMediaOption(for: .legible)).toEventually(equal(.off))
    }

    func testSelectAudibleOnOption() throws {
        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        expect(player.mediaSelectionOptions(for: .audible)).toEventuallyNot(beEmpty())

        let mediaOption = try unwrap(player.mediaSelectionOptions(for: .audible).first { option in
            option.languageIdentifier == "fr"
        })
        player.select(mediaOption: mediaOption, for: .audible)
        expect(player.selectedMediaOption(for: .audible)).toEventually(haveLanguageIdentifier("fr"))
        expect(player.currentMediaOption(for: .audible)).to(haveLanguageIdentifier("fr"))
    }

    func testSelectAudibleAutomaticOptionDoesNothing() {
        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        expect(player.mediaSelectionOptions(for: .audible)).toEventuallyNot(beEmpty())

        player.select(mediaOption: .automatic, for: .audible)
        expect(player.selectedMediaOption(for: .audible)).toEventually(haveLanguageIdentifier("en"))
        expect(player.currentMediaOption(for: .audible)).to(haveLanguageIdentifier("en"))
    }

    func testSelectAudibleOffOptionDoesNothing() {
        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        expect(player.mediaSelectionOptions(for: .audible)).toEventuallyNot(beEmpty())

        player.select(mediaOption: .off, for: .audible)
        expect(player.selectedMediaOption(for: .audible)).toEventually(haveLanguageIdentifier("en"))
        expect(player.currentMediaOption(for: .audible)).to(haveLanguageIdentifier("en"))
    }

    func testSelectLegibleOnOption() throws {
        MediaAccessibilityDisplayType.forcedOnly.apply()

        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        expect(player.mediaSelectionOptions(for: .legible)).toEventuallyNot(beEmpty())

        let mediaOption = try unwrap(player.mediaSelectionOptions(for: .legible).first { option in
            option.languageIdentifier == "ja"
        })
        player.select(mediaOption: mediaOption, for: .legible)
        expect(player.selectedMediaOption(for: .legible)).toEventually(haveLanguageIdentifier("ja"))
        expect(player.currentMediaOption(for: .legible)).to(haveLanguageIdentifier("ja"))
    }

    func testSelectLegibleAutomaticOption() {
        MediaAccessibilityDisplayType.forcedOnly.apply()

        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        expect(player.mediaSelectionOptions(for: .legible)).toEventuallyNot(beEmpty())

        player.select(mediaOption: .automatic, for: .legible)
        expect(player.selectedMediaOption(for: .legible)).toEventually(equal(.automatic))
        expect(player.currentMediaOption(for: .legible)).to(equal(.off))
    }

    func testSelectLegibleOffOption() {
        MediaAccessibilityDisplayType.automatic.apply()

        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        expect(player.mediaSelectionOptions(for: .legible)).toEventuallyNot(beEmpty())

        player.select(mediaOption: .off, for: .legible)
        expect(player.selectedMediaOption(for: .legible)).toEventually(equal(.off))
        expect(player.currentMediaOption(for: .legible)).to(equal(.off))
    }

    func testAudibleSelectionIsPreservedBetweenItems() throws {
        MediaAccessibilityDisplayType.alwaysOn(languageCode: "en").apply()

        let player = Player(items: [
            .simple(url: Stream.onDemandWithOptions.url),
            .simple(url: Stream.onDemandWithOptions.url),
        ])
        expect(player.mediaSelectionOptions(for: .audible)).toEventuallyNot(beEmpty())

        let mediaOption = try unwrap(player.mediaSelectionOptions(for: .audible).first { option in
            option.languageIdentifier == "fr"
        })
        player.select(mediaOption: mediaOption, for: .audible)
        expect(player.currentMediaOption(for: .audible)).toEventually(haveLanguageIdentifier("fr"))

        player.advanceToNextItem()
        expect(player.currentMediaOption(for: .audible)).toEventually(haveLanguageIdentifier("fr"))
    }

    func testLegibleSelectionIsPreservedBetweenItems() throws {
        MediaAccessibilityDisplayType.alwaysOn(languageCode: "en").apply()

        let player = Player(items: [
            .simple(url: Stream.onDemandWithOptions.url),
            .simple(url: Stream.onDemandWithOptions.url),
        ])
        expect(player.mediaSelectionOptions(for: .legible)).toEventuallyNot(beEmpty())

        let mediaOption = try unwrap(player.mediaSelectionOptions(for: .legible).first { option in
            option.languageIdentifier == "fr"
        })
        player.select(mediaOption: mediaOption, for: .legible)
        expect(player.currentMediaOption(for: .legible)).toEventually(haveLanguageIdentifier("fr"))

        player.advanceToNextItem()
        expect(player.currentMediaOption(for: .legible)).toEventually(haveLanguageIdentifier("fr"))
    }

    func testLegibleOptionSwitchFromOffToAutomatic() {
        MediaAccessibilityDisplayType.forcedOnly.apply()

        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        expect(player.mediaSelectionOptions(for: .legible)).toEventuallyNot(beEmpty())
        player.select(mediaOption: .automatic, for: .legible)

        expect(player.selectedMediaOption(for: .legible)).toEventually(equal(.automatic))
        expect(player.currentMediaOption(for: .legible)).to(equal(.off))
    }

    func testObservabilityWhenTogglingBetweenOffAndAutomatic() {
        MediaAccessibilityDisplayType.forcedOnly.apply()

        let player = Player(item: .simple(url: Stream.onDemandWithOptions.url))
        expect(player.mediaSelectionOptions(for: .legible)).toEventuallyNot(beEmpty())

        expectChange(from: player) {
            player.select(mediaOption: .automatic, for: .legible)
        }
        expectChange(from: player) {
            player.select(mediaOption: .off, for: .legible)
        }
    }
}

private extension MediaSelectionTests {
    func group(for characteristic: AVMediaCharacteristic, in player: Player) throws -> AVMediaSelectionGroup? {
        guard let item = player.systemPlayer.currentItem else { return nil }
        nonisolated(unsafe) let asset = item.asset
        return try waitForSingleOutput(from: AsyncPublisher {
            try await asset.loadMediaSelectionGroup(for: characteristic)
        })
    }
}
