//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import CoreMedia
import PillarboxExpectations
import PillarboxStreams
import Testing

private let kBlockedTimeRange = CMTimeRange(start: .init(value: 20, timescale: 1), end: .init(value: 60, timescale: 1))
private let kOverlappingBlockedTimeRange = CMTimeRange(start: .init(value: 50, timescale: 1), end: .init(value: 100, timescale: 1))
private let kNestedBlockedTimeRange = CMTimeRange(start: .init(value: 30, timescale: 1), end: .init(value: 50, timescale: 1))

@MainActor
struct BlockedTimeRangeTests {
    @Test
    func seekInBlockedTimeRange() async {
        let player = Player(item: .simple(url: Stream.onDemand.url, metadata: .blockedTimeRange))
        await expectEventually(player.streamType, equals: .onDemand)
        player.seek(at(.init(value: 30, timescale: 1))) { _ in }
        await expectAlways(!kBlockedTimeRange.containsTime(player.time()), during: .seconds(2))
        #expect(player.time() == kBlockedTimeRange.end)
    }

    @Test
    func seekInOverlappingBlockedTimeRange() async {
        let player = Player(item: .simple(url: Stream.onDemand.url, metadata: .overlappingBlockedTimeRanges))
        await expectEventually(player.streamType, equals: .onDemand)
        player.seek(at(.init(value: 30, timescale: 1))) { _ in }
        await expectAlways(!kOverlappingBlockedTimeRange.containsTime(player.time()), during: .seconds(2))
        #expect(player.time() == kOverlappingBlockedTimeRange.end)
    }

    @Test
    func seekInNestedBlockedTimeRange() async {
        let player = Player(item: .simple(url: Stream.onDemand.url, metadata: .nestedBlockedTimeRanges))
        await expectEventually(player.streamType, equals: .onDemand)
        player.seek(at(.init(value: 40, timescale: 1))) { _ in }
        await expectAlways(!kNestedBlockedTimeRange.containsTime(player.time()), during: .seconds(2))
        #expect(player.time() == kBlockedTimeRange.end)
    }

    @Test
    func blockedTimeRangeTraversal() async {
        let item = PlayerItem.simple(url: Stream.onDemand.url, metadata: .blockedTimeRange)
        let player = Player(item: item)
        player.resume(at(.init(value: 29, timescale: 1)), in: item)
        player.play()
        await expectEventually(player.time() > kBlockedTimeRange.end)
    }

    @Test
    func onDemandStartInBlockedTimeRange() async {
        let item = PlayerItem.simple(url: Stream.onDemand.url, metadata: .blockedTimeRange)
        let player = Player(item: item)
        player.resume(at(.init(value: 30, timescale: 1)), in: item)
        await expectEventually(player.time(), equals: kBlockedTimeRange.end)
    }
}

private extension PlayerMetadata {
    static let blockedTimeRange = PlayerMetadata(timeRanges: [
        .init(kind: .blocked, start: kBlockedTimeRange.start, end: kBlockedTimeRange.end)
    ])

    static let overlappingBlockedTimeRanges = PlayerMetadata(timeRanges: [
        .init(kind: .blocked, start: kBlockedTimeRange.start, end: kBlockedTimeRange.end),
        .init(kind: .blocked, start: kOverlappingBlockedTimeRange.start, end: kOverlappingBlockedTimeRange.end),
    ])

    static let nestedBlockedTimeRanges = PlayerMetadata(timeRanges: [
        .init(kind: .blocked, start: kBlockedTimeRange.start, end: kBlockedTimeRange.end),
        .init(kind: .blocked, start: kNestedBlockedTimeRange.start, end: kNestedBlockedTimeRange.end),
    ])
}
