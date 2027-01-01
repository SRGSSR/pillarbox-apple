//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import Foundation
import PillarboxExpectations
import PillarboxStreams
import Testing

#if os(iOS)
@MainActor
struct DownloaderTests {
    private let session = DownloadSessionMock(name: "DownloaderTests")

    @Test
    func empty() {
        let store = AssetDownloadStoreMock()
        let downloader = Downloader(store: store, session: session)
        #expect(downloader.downloads.isEmpty)
        #expect(store.downloadRecords().isEmpty)
    }

    @Test
    func restore() {
        let store = AssetDownloadStoreMock(preloadedInputs: [
            .playable(url: Stream.download.url)
        ])
        let downloader = Downloader(store: store, session: session)
        #expect(downloader.downloads.count == 1)
        #expect(store.downloadRecords().count == 1)
    }

    @Test
    func addSingle() {
        let store = AssetDownloadStoreMock()
        let downloader = Downloader(store: store, session: session)
        let download = downloader.addDownload(for: .playable(url: Stream.download.url))
        #expect(downloader.downloads == [download])
        #expect(store.downloadRecords().count == 1)
    }

    @Test
    func addDifferent() {
        let store = AssetDownloadStoreMock()
        let downloader = Downloader(store: store, session: session)
        let download1 = downloader.addDownload(for: .playable(url: Stream.download.url))
        let download2 = downloader.addDownload(for: .playable(url: Stream.mediumOnDemand.url))
        #expect(download1 != download2)
        #expect(downloader.downloads == [download1, download2])
        #expect(store.downloadRecords().count == 2)
    }

    @Test
    func addIdentical() {
        let store = AssetDownloadStoreMock()
        let downloader = Downloader(store: store, session: session)
        let download1 = downloader.addDownload(for: .playable(url: Stream.download.url))
        let download2 = downloader.addDownload(for: .playable(url: Stream.download.url))
        #expect(download1 == download2)
        #expect(downloader.downloads == [download1])
        #expect(store.downloadRecords().count == 1)
    }

    @Test
    func downloadWithMatchingInput() {
        let downloader = Downloader(store: AssetDownloadStoreMock(), session: session)
        let input = AssetLoaderMock.Input.playable(url: Stream.download.url)
        let download = downloader.addDownload(for: input)
        #expect(downloader.download(matching: input) == download)
    }

    @Test
    func downloadWithNonMatchingInput() {
        let downloader = Downloader(store: AssetDownloadStoreMock(), session: session)
        downloader.addDownload(for: .playable(url: Stream.download.url))
        #expect(downloader.download(matching: .playable(url: Stream.mediumOnDemand.url)) == nil)
    }

    @Test
    func relatedPlayerItem() async {
        let downloader = Downloader(store: AssetDownloadStoreMock(), session: session)
        let download = downloader.addDownload(for: .playable(url: Stream.download.url))
        await expectEventually(download.state, equals: .completed)
        let item = downloader.playerItem(for: download, trackerAdapters: [])
        #expect(item != nil)
    }

    @Test
    func unrelatedPlayerItem() async {
        let downloader1 = Downloader(store: AssetDownloadStoreMock(), session: session)
        let download1 = downloader1.addDownload(for: .playable(url: Stream.download.url))
        await expectEventually(download1.state, equals: .completed)

        let downloader2 = Downloader(store: AssetDownloadStoreMock(), session: session)
        let download2 = downloader2.addDownload(for: .playable(url: Stream.download.url))
        await expectEventually(download2.state, equals: .completed)

        #expect(downloader2.playerItem(for: download1, trackerAdapters: []) == nil)
    }

    @Test
    func remove() {
        let store = AssetDownloadStoreMock()
        let downloader = Downloader(store: store, session: session)
        let download = downloader.addDownload(for: .playable(url: Stream.download.url))
        downloader.removeDownload(download)
        #expect(downloader.downloads.isEmpty)
        #expect(download.state == .completed)
        #expect(store.downloadRecords().isEmpty)
    }

    @Test
    func removeUnrelated() {
        let store1 = AssetDownloadStoreMock()
        let downloader1 = Downloader(store: store1, session: session)
        let download1 = downloader1.addDownload(for: .playable(url: Stream.download.url))

        let downloader2 = Downloader(store: AssetDownloadStoreMock(), session: session)
        downloader2.removeDownload(download1)
        #expect(download1.state == .running)
        #expect(store1.downloadRecords().count == 1)
    }

    @Test
    func removeAll() {
        let store = AssetDownloadStoreMock()
        let downloader = Downloader(store: store, session: session)
        let download1 = downloader.addDownload(for: .playable(url: Stream.download.url))
        let download2 = downloader.addDownload(for: .playable(url: Stream.mediumOnDemand.url))
        downloader.removeAllDownloads()
        #expect(downloader.downloads.isEmpty)
        #expect(store.downloadRecords().isEmpty)
        #expect(download1.state == .completed)
        #expect(download2.state == .completed)
    }

    @Test
    func deallocation() {
        var downloader: Downloader? = .init(store: AssetDownloadStoreMock(), session: session)
        downloader?.addDownload(for: .playable(url: Stream.download.url))

        weak let weakDownloader = downloader
        autoreleasepool {
            downloader = nil
        }
        #expect(weakDownloader == nil)
    }
}
#endif
