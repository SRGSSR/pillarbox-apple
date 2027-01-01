//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import AVFoundation
import MediaPlayer
import Testing

struct PlayerMetadataTests {
    private static func value(for identifier: AVMetadataIdentifier, in items: [AVMetadataItem]) async throws -> Any? {
        guard let item = AVMetadataItem.metadataItems(from: items, filteredByIdentifier: identifier).first else { return nil }
        return try await item.load(.value)
    }

    @Test
    func nowPlayingInfo() throws {
        let metadata = PlayerMetadata(
            title: "title",
            subtitle: "subtitle",
            imageSource: .image(try #require(UIImage(systemName: "circle")?.pngData()))
        )
        let nowPlayingInfo = metadata.nowPlayingInfo
        #expect(nowPlayingInfo[MPMediaItemPropertyTitle] as? String == "title")
        #expect(nowPlayingInfo[MPMediaItemPropertyArtist] as? String == "subtitle")
        #expect(nowPlayingInfo[MPMediaItemPropertyArtwork] != nil)
    }

    @Test
    func externalMetadata() async throws {
        let metadata = PlayerMetadata(
            identifier: "identifier",
            title: "title",
            subtitle: "subtitle",
            description: "description",
            imageSource: .image(try #require(UIImage(systemName: "circle")?.pngData())),
            episodeInformation: .init(episode: 3, season: 2)
        )
        let externalMetadata = metadata.externalMetadata
        let identifier = try await Self.value(for: .commonIdentifierAssetIdentifier, in: externalMetadata) as? String
        #expect(identifier == "identifier")
        let title = try await Self.value(for: .commonIdentifierTitle, in: externalMetadata) as? String
        #expect(title == "title")
        let subtitle = try await Self.value(for: .iTunesMetadataTrackSubTitle, in: externalMetadata) as? String
        #expect(subtitle == "subtitle")
        let description = try await Self.value(for: .commonIdentifierDescription, in: externalMetadata) as? String
        #expect(description == "description")
        let creationDate = try await Self.value(for: .quickTimeUserDataCreationDate, in: externalMetadata) as? String
        #expect(creationDate == "S2, E3")

        let artwork = try await Self.value(for: .commonIdentifierArtwork, in: externalMetadata)
#if os(tvOS)
        #expect(artwork != nil)
#else
        #expect(artwork == nil)
#endif
    }
}
