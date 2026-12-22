//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import AVFoundation
import PillarboxStreams
import Testing

@MainActor
struct TextStyleRulesTests {
    private static let textStyleRules = [
        AVTextStyleRule(textMarkupAttributes: [
            kCMTextMarkupAttribute_ForegroundColorARGB: [1, 1, 0, 0],
            kCMTextMarkupAttribute_ItalicStyle: true,
        ]),
    ]

    @Test
    func defaultWithEmptyPlayer() {
        let player = Player()
        #expect(player.textStyleRules.isEmpty)
    }

    @Test
    func defaultWithLoadedPlayer() {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        #expect(player.textStyleRules.isEmpty)
        #expect(player.queuePlayer.currentItem?.textStyleRules?.isEmpty == true)
    }

    @Test
    func styleUpdate() {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        player.textStyleRules = Self.textStyleRules
        #expect(player.textStyleRules == Self.textStyleRules)
        #expect(player.queuePlayer.currentItem?.textStyleRules == Self.textStyleRules)
    }

    @Test
    func stylePreservedBetweenItems() {
        let player = Player(items: [
            .simple(url: Stream.shortOnDemand.url),
            .simple(url: Stream.onDemand.url),
        ])
        player.textStyleRules = Self.textStyleRules
        player.advanceToNextItem()
        #expect(player.queuePlayer.currentItem?.textStyleRules == Self.textStyleRules)
    }
}
