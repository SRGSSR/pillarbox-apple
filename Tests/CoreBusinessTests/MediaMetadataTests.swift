//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxCoreBusiness

import Testing

struct MediaMetadataTests {
    private static func metadata(_ kind: Mock.MediaCompositionKind) throws -> MediaMetadata {
        try MediaMetadata(
            mediaCompositionResponse: .init(
                mediaComposition: Mock.mediaComposition(kind),
                data: .init(),
                response: .init()
            ),
            dataProvider: DataProvider()
        )
    }

    @Test
    func standardMetadata() throws {
        let metadata = try Self.metadata(.onDemand)
        #expect(metadata.title == "Yadebat")
        #expect(metadata.subtitle(dateFormat: .standard) == "On réunit des ex après leur rupture")
        #expect(metadata.description == """
        Dans ce nouvel épisode de YADEBAT, Mélissa réunit 3 couples qui se sont séparés récemment. \
        Elles les a questionné en face à face pour connaître leurs différents ressentis et réactions.
        """)
        #expect(metadata.episodeInformation == .init(episode: 12, season: 2))
    }

    @Test
    func redundantMetadata() throws {
        let metadata = try Self.metadata(.redundant)
        #expect(metadata.title == "19h30")
        #expect(metadata.subtitle(dateFormat: .standard)?.contains("February") == true)
        #expect(metadata.description == nil)
        #expect(metadata.episodeInformation == nil)
    }

    @Test
    func liveMetadata() throws {
        let metadata = try Self.metadata(.live)
        #expect(metadata.title == "La 1ère en direct")
        #expect(metadata.subtitle(dateFormat: .standard) == nil)
        #expect(metadata.description == nil)
        #expect(metadata.episodeInformation == nil)
    }

    @Test
    func mainChapter() throws {
        let metadata = try Self.metadata(.onDemand)
        #expect(metadata.mainChapter.urn == metadata.mediaComposition.chapterUrn)
    }

    @Test
    func chapters() throws {
        let metadata = try Self.metadata(.mixed)
        #expect(metadata.chapters.count == 10)
    }

    @Test
    func audioChapterRemoval() throws {
        let metadata = try Self.metadata(.audioChapters)
        #expect(metadata.chapters.isEmpty)
    }

    @Test
    func analytics() throws {
        let metadata = try Self.metadata(.onDemand)
        #expect(!metadata.analyticsData.isEmpty)
        #expect(!metadata.analyticsMetadata.isEmpty)
    }

    @Test
    func missingChapterAnalytics() throws {
        let metadata = try Self.metadata(.missingAnalytics)
        #expect(metadata.analyticsData.isEmpty)
        #expect(metadata.analyticsMetadata.isEmpty)
    }
}
