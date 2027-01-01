//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import Foundation
import PillarboxStreams
import Testing

#if os(iOS)
struct DownloadSizeTests {
    @Test
    func valid() throws {
        let size = try #require(DownloadSize(completed: 50, total: 100))
        #expect(size.completed == 50)
        #expect(size.total == 100)
    }

    @Test
    func invalid() {
        #expect(DownloadSize(completed: 50, total: 0) == nil)
    }

    @Test
    func total() throws {
        let size = try #require(DownloadSize(total: 100))
        #expect(size.completed == 100)
        #expect(size.total == 100)
    }

    @Test
    func completedNeverLargerThanTotal() throws {
        let size = try #require(DownloadSize(completed: 150, total: 100))
        #expect(size.completed == 100)
        #expect(size.total == 100)
    }

    @Test
    func completedNeverNegative() throws {
        let size = try #require(DownloadSize(completed: -10, total: 100))
        #expect(size.completed == 0)
        #expect(size.total == 100)
    }

    @Test
    func singleFileUrl() throws {
        let url = try #require(Bundle.module.url(forResource: "file_10_bytes", withExtension: nil, subdirectory: "FileResources"))
        let size = try #require(DownloadSize(url: url))
        #expect(size.completed == 10)
        #expect(size.total == 10)
    }

    @Test
    func folderUrl() throws {
        let url = try #require(Bundle.module.url(forResource: "folder_20_bytes", withExtension: nil, subdirectory: "FileResources"))
        let size = try #require(DownloadSize(url: url))
        #expect(size.completed == 20)
        #expect(size.total == 20)
    }

    @Test
    func nestedFolderUrl() throws {
        let url = try #require(Bundle.module.url(forResource: "nested_folder_30_bytes", withExtension: nil, subdirectory: "FileResources"))
        let size = try #require(DownloadSize(url: url))
        #expect(size.completed == 30)
        #expect(size.total == 30)
    }

    @Test
    func nonLocalUrl() {
        #expect(DownloadSize(url: Stream.onDemand.url) == nil)
    }

    @Test
    func missingFileUrl() {
        #expect(DownloadSize(url: URL(filePath: "/tmp/missing")) == nil)
    }
}
#endif
