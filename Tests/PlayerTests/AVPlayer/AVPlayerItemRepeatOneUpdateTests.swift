//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import AVFoundation
import Testing

@MainActor
struct AVPlayerItemRepeatOneUpdateTests {
    @Test
    func playerItemsWithoutCurrentItem() {
        let previousContents: [AssetContent] = [
            .test(id: "1"),
            .test(id: "2"),
            .test(id: "3"),
            .test(id: "4"),
            .test(id: "5"),
        ]
        let currentContents: [AssetContent] = [
            .test(id: "A"),
            .test(id: "B"),
            .test(id: "C"),
        ]
        let items = AVPlayerItem.playerItems(
            for: currentContents,
            replacing: previousContents,
            currentItem: nil,
            repeatMode: .one,
            length: .max,
            configuration: .default,
            resumeState: nil,
            limits: .none
        )
        #expect(items.map(\.id) == [UUID("A"), UUID("A"), UUID("B"), UUID("C")])
    }

    @Test
    func playerItemsWithPreservedCurrentItem() {
        let currentItemContent = AssetContent.test(id: "3")
        let previousContents: [AssetContent] = [
            .test(id: "1"),
            .test(id: "2"),
            currentItemContent,
            .test(id: "4"),
            .test(id: "5"),
        ]
        let currentContents = [
            .test(id: "A"),
            currentItemContent,
            .test(id: "B"),
            .test(id: "C"),
        ]
        let currentItem = currentItemContent.playerItem(reload: false, configuration: .default, resumeState: nil)
        let items = AVPlayerItem.playerItems(
            for: currentContents,
            replacing: previousContents,
            currentItem: currentItem,
            repeatMode: .one,
            length: .max,
            configuration: .default,
            resumeState: nil,
            limits: .none
        )
        #expect(items.map(\.id) == [UUID("3"), UUID("3"), UUID("B"), UUID("C")])
        #expect(items.first == currentItem)
    }

    @Test
    func playerItemsWithPreservedCurrentItemAtEnd() {
        let currentItemContent = AssetContent.test(id: "3")
        let previousContents = [
            .test(id: "1"),
            .test(id: "2"),
            currentItemContent,
            .test(id: "4"),
            .test(id: "5"),
        ]
        let currentContents = [
            .test(id: "A"),
            .test(id: "B"),
            .test(id: "C"),
            currentItemContent,
        ]
        let currentItem = currentItemContent.playerItem(reload: false, configuration: .default, resumeState: nil)
        let items = AVPlayerItem.playerItems(
            for: currentContents,
            replacing: previousContents,
            currentItem: currentItem,
            repeatMode: .one,
            length: .max,
            configuration: .default,
            resumeState: nil,
            limits: .none
        )
        #expect(items.map(\.id) == [UUID("3"), UUID("3")])
        #expect(items.first == currentItem)
    }

    @Test
    func playerItemsWithUnknownCurrentItem() {
        let previousContents: [AssetContent] = [
            .test(id: "1"),
            .test(id: "2"),
        ]
        let currentContents: [AssetContent] = [
            .test(id: "A"),
            .test(id: "B"),
        ]
        let unknownItem = AssetContent.test(id: "1").playerItem(reload: false, configuration: .default, resumeState: nil)
        let items = AVPlayerItem.playerItems(
            for: currentContents,
            replacing: previousContents,
            currentItem: unknownItem,
            repeatMode: .one,
            length: .max,
            configuration: .default,
            resumeState: nil,
            limits: .none
        )
        #expect(items.map(\.id) == [UUID("A"), UUID("A"), UUID("B")])
    }

    @Test
    func playerItemsWithCurrentItemReplacedByAnotherItem() {
        let currentItemContent = AssetContent.test(id: "1")
        let otherContent = AssetContent.test(id: "2")
        let previousContents = [
            currentItemContent,
            otherContent,
            .test(id: "3"),
        ]
        let currentContents = [
            .test(id: "3"),
            otherContent,
            .test(id: "C"),
        ]
        let currentItem = currentItemContent.playerItem(reload: false, configuration: .default, resumeState: nil)
        let items = AVPlayerItem.playerItems(
            for: currentContents,
            replacing: previousContents,
            currentItem: currentItem,
            repeatMode: .one,
            length: .max,
            configuration: .default,
            resumeState: nil,
            limits: .none
        )
        #expect(items.map(\.id) == [UUID("2"), UUID("2"), UUID("C")])
    }

    @Test
    func playerItemsWithUpdatedCurrentItem() {
        let currentItemContent = AssetContent.test(id: "1")
        let previousContents: [AssetContent] = [
            .test(id: "1"),
            .test(id: "2"),
            .test(id: "3"),
        ]
        let currentContents = [
            currentItemContent,
            .test(id: "2"),
            .test(id: "3"),
        ]
        let currentItem = currentItemContent.playerItem(reload: false, configuration: .default, resumeState: nil)
        let items = AVPlayerItem.playerItems(
            for: currentContents,
            replacing: previousContents,
            currentItem: currentItem,
            repeatMode: .one,
            length: .max,
            configuration: .default,
            resumeState: nil,
            limits: .none
        )
        #expect(items.map(\.id) == [UUID("1"), UUID("1"), UUID("2"), UUID("3")])
        #expect(items.first == currentItem)
    }

    @Test
    func playerItemsLength() {
        let currentContents: [AssetContent] = [
            .test(id: "A"),
            .test(id: "B"),
            .test(id: "C"),
            .test(id: "D"),
        ]
        let items = AVPlayerItem.playerItems(
            for: currentContents,
            replacing: [],
            currentItem: nil,
            repeatMode: .one,
            length: 2,
            configuration: .default,
            resumeState: nil,
            limits: .none
        )
        #expect(items.map(\.id) == [UUID("A"), UUID("A")])
    }
}
