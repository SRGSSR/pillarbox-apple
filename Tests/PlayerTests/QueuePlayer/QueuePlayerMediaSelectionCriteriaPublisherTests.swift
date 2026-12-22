//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import AVFoundation
import PillarboxExpectations
import Testing

@MainActor
// swiftlint:disable:next attributes type_name
struct QueuePlayerMediaSelectionCriteriaPublisherTests {
    @Test
    func defaultValue() async {
        let player = QueuePlayer()
        await expectAtLeastEqualPublished(
            values: [[:]],
            from: player.mediaSelectionCriteriaPublisher()
        )
    }

    @Test
    func initialValue() async {
        let player = QueuePlayer()
        let criteria = AVPlayerMediaSelectionCriteria(
            preferredLanguages: ["en", "fr"],
            preferredMediaCharacteristics: [.transcribesSpokenDialogForAccessibility, .describesMusicAndSoundForAccessibility]
        )
        player.setMediaSelectionCriteria(criteria, forMediaCharacteristic: .legible)
        await expectAtLeastEqualPublished(
            values: [
                [.legible: criteria]
            ],
            from: player.mediaSelectionCriteriaPublisher()
        )
    }

    @Test
    func update() async {
        let player = QueuePlayer()
        let criteria = AVPlayerMediaSelectionCriteria(
            preferredLanguages: ["en", "fr"],
            preferredMediaCharacteristics: [.transcribesSpokenDialogForAccessibility, .describesMusicAndSoundForAccessibility]
        )
        await expectAtLeastEqualPublished(
            values: [
                [.legible: criteria]
            ],
            from: player.mediaSelectionCriteriaPublisher().dropFirst()
        ) {
            player.setMediaSelectionCriteria(criteria, forMediaCharacteristic: .legible)
        }
    }

    @Test
    func reset() async {
        let player = QueuePlayer()
        let criteria = AVPlayerMediaSelectionCriteria(
            preferredLanguages: ["en", "fr"],
            preferredMediaCharacteristics: [.transcribesSpokenDialogForAccessibility, .describesMusicAndSoundForAccessibility]
        )
        player.setMediaSelectionCriteria(criteria, forMediaCharacteristic: .legible)
        await expectAtLeastEqualPublished(
            values: [[:]],
            from: player.mediaSelectionCriteriaPublisher().dropFirst()
        ) {
            player.setMediaSelectionCriteria(nil, forMediaCharacteristic: .legible)
        }
    }
}
