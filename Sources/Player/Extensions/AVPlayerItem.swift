//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import AVFoundation
import AVKit

nonisolated(unsafe) private var kIdKey: Void?

nonisolated extension AVPlayerItem {
    var timeRange: CMTimeRange {
        TimeProperties.timeRange(loadedTimeRanges: loadedTimeRanges, seekableTimeRanges: seekableTimeRanges)
    }
}

nonisolated extension AVPlayerItem {
    /// The underlying asset, readable from any thread.
    ///
    /// The asset is set at creation and never changes, but the SDK isolates the associated property to the main actor.
    var underlyingAsset: AVAsset {
        // swiftlint:disable:next force_cast
        value(forKey: "asset") as! AVAsset
    }
}

nonisolated extension AVPlayerItem: PlaybackResource {
    func contains(url: URL) -> Bool {
        (underlyingAsset as? AVURLAsset)?.url == url
    }
}

nonisolated extension AVPlayerItem {
    /// Returns the list of `AVPlayerItems` to load into an `AVQueuePlayer` when a list of contents replaces a previous
    /// one.
    ///
    /// - Parameters:
    ///   - currentContents: The current list of contents.
    ///   - previousContents: The previous list of contents.
    ///   - currentItem: The item currently being played by the player.
    ///   - repeatMode: The current repeat mode setting.
    ///   - length: The maximum number of items to return.
    ///   - configuration: The player configuration.
    ///   - limits: Limits applied by the player.
    ///   - resumeState: The state to resume from.
    /// - Returns: The list of player items to load into the player.
    @MainActor
    static func playerItems(
        for currentContents: [AssetContent],
        replacing previousContents: [AssetContent],
        currentItem: AVPlayerItem?,
        repeatMode: RepeatMode,
        length: Int,
        configuration: PlayerConfiguration,
        resumeState: ResumeState?,
        limits: PlayerLimits
    ) -> [AVPlayerItem] {
        let sources = itemSources(for: currentContents, replacing: previousContents, currentItem: currentItem)
        let updatedSources = updatedItemSources(sources, repeatMode: repeatMode, firstContent: currentContents.first)
        return playerItems(from: updatedSources, length: length, reload: false, configuration: configuration, resumeState: resumeState, limits: limits)
    }

    private static func updatedItemSources(_ sources: [ItemSource], repeatMode: RepeatMode, firstContent: AssetContent?) -> [ItemSource] {
        switch repeatMode {
        case .off:
            return sources
        case .one:
            guard let firstSource = sources.first else { return sources }
            var updatedSources = sources
            updatedSources.insert(firstSource.copy(), at: 1)
            return updatedSources
        case .all:
            guard let firstContent else { return sources }
            var updatedSources = sources
            updatedSources.append(.new(content: firstContent))
            return updatedSources
        }
    }

    private static func itemSources(
        for currentContents: [AssetContent],
        replacing previousContents: [AssetContent],
        currentItem: AVPlayerItem?
    ) -> [ItemSource] {
        guard let currentItem else { return newItemSources(from: Array(currentContents)) }
        if let currentIndex = matchingIndex(for: currentItem, in: currentContents) {
            let currentContent = currentContents[currentIndex]
            if findContent(currentContent, in: previousContents) {
                return [.reused(content: currentContent, item: currentItem)] + newItemSources(from: Array(currentContents.suffix(from: currentIndex + 1)))
            }
            else {
                return newItemSources(from: Array(currentContents.suffix(from: currentIndex)))
            }
        }
        else if let commonIndex = firstCommonIndex(in: currentContents, matching: previousContents, after: currentItem) {
            return newItemSources(from: Array(currentContents.suffix(from: commonIndex)))
        }
        else {
            return newItemSources(from: Array(currentContents))
        }
    }

    @MainActor
    static func playerItems(
        from items: [PlayerItem],
        after index: Int,
        repeatMode: RepeatMode,
        length: Int,
        reload: Bool,
        configuration: PlayerConfiguration,
        resumeState: ResumeState?,
        limits: PlayerLimits
    ) -> [AVPlayerItem] {
        let afterContents = items.suffix(from: index).map(\.content)
        let sources = updatedItemSources(newItemSources(from: afterContents), repeatMode: repeatMode, firstContent: items.first?.content)
        return playerItems(from: sources, length: length, reload: reload, configuration: configuration, resumeState: resumeState, limits: limits)
    }

    @MainActor
    private static func playerItems(
        from sources: [ItemSource],
        length: Int,
        reload: Bool,
        configuration: PlayerConfiguration,
        resumeState: ResumeState?,
        limits: PlayerLimits
    ) -> [AVPlayerItem] {
        sources
            .prefix(length)
            .map { source in
                let item = source.playerItem(reload: reload, configuration: configuration, resumeState: resumeState)
                limits.apply(to: item)
                return item
            }
    }

    private static func newItemSources(from contents: [AssetContent]) -> [ItemSource] {
        contents.map { .new(content: $0) }
    }

    private static func matchingIndex(for item: AVPlayerItem, in contents: [AssetContent]) -> Int? {
        contents.firstIndex { $0.id == item.id }
    }

    private static func firstMatchingIndex(for contents: [AssetContent], in other: [AssetContent]) -> Int? {
        guard let match = contents.first(where: { content in
            other.contains(where: { $0.id == content.id })
        }) else {
            return nil
        }
        return matchingIndex(for: match, in: other)
    }

    private static func matchingIndex(for content: AssetContent, in contents: [AssetContent]) -> Int? {
        contents.firstIndex { $0.id == content.id }
    }

    private static func findContent(_ content: AssetContent, in contents: [AssetContent]) -> Bool {
        guard let match = contents.first(where: { $0.id == content.id }) else { return false }
        return match.resource == content.resource
    }

    private static func firstCommonIndex(in contents: [AssetContent], matching other: [AssetContent], after item: AVPlayerItem) -> Int? {
        guard let matchIndex = matchingIndex(for: item, in: other) else { return nil }
        return firstMatchingIndex(for: Array(other.suffix(from: matchIndex + 1)), in: contents)
    }
}

nonisolated extension AVPlayerItem {
    /// An identifier for player items delivered by the same data source.
    private(set) var id: UUID? {
        get {
            objc_getAssociatedObject(self, &kIdKey) as? UUID
        }
        set {
            objc_setAssociatedObject(self, &kIdKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    /// Assigns an identifier for player items delivered by the same data source.
    ///
    /// - Parameter id: The id to assign.
    /// - Returns: The receiver with the id assigned to it.
    func withId(_ id: UUID) -> AVPlayerItem {
        self.id = id
        return self
    }

    @MainActor
    func updated(with content: AssetContent) -> AVPlayerItem {
        externalMetadata = content.metadata.externalMetadata
#if os(tvOS)
        interstitialTimeRanges = content.metadata.blockedTimeRanges.map { timeRange in
            .init(timeRange: timeRange)
        }
        if ProcessInfo.processInfo.operatingSystemVersion.majorVersion != 26 {
            navigationMarkerGroups = [
                AVNavigationMarkersGroup(title: "chapters", timedNavigationMarkers: content.metadata.timedNavigationMarkers)
            ]
        }
#endif
        return self
    }
}
