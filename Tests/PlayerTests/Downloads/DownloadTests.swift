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
private struct MetadataError: Error {}

@MainActor
struct DownloadTests {
    // swiftlint:disable:previous type_body_length
    private let session = DownloadSessionMock(name: "DownloadTests")

    /// Blocks the main thread so that updates sent by a running download in the meantime are still pending afterwards.
    private func accumulatePendingUpdates() {
        Thread.sleep(forTimeInterval: 0.2)
    }

    @Test
    func runningWithImmediatePreparation() throws {
        let downloader = Downloader(store: AssetDownloadStoreMock(), session: session)
        let download = downloader.addDownload(for: .playable(url: Stream.download.url))
        #expect(download.state == .running)
        let size = try #require(download.size)
        #expect(size.completed == 0)
        #expect(download.progress == 0)
    }

    @Test
    func runningWithAsynchronousPreparation() {
        let downloader = Downloader(store: AssetDownloadStoreMock(), session: session)
        let download = downloader.addDownload(for: .playable(url: Stream.download.url, after: 0.1))
        #expect(download.state == .preparing)
        #expect(download.size == nil)
        #expect(download.progress == 0)
    }

    @Test
    func completion() async throws {
        let store = AssetDownloadStoreMock()
        let downloader = Downloader(store: store, session: session)
        let download = downloader.addDownload(for: .playable(url: Stream.download.url, after: 0.1))
        await expectEventually(download.state, equals: .completed)
        let size = try #require(download.size)
        #expect(size.completed == size.total)
        #expect(download.progress == 1)
        #expect(download.error == nil)
        #expect(store.downloadRecord(forId: download.id) != nil)
        let fileUrl = try #require(download.fileUrl)
        #expect(FileManager.default.fileExists(atPath: fileUrl.path()))
    }

    @Test
    func suspend() async {
        let downloader = Downloader(store: AssetDownloadStoreMock(), session: session)
        let download = downloader.addDownload(for: .playable(url: Stream.download.url))
        download.suspend()
        await expectEventually(download.state, equals: .suspended)
    }

    @Test
    func resume() async {
        let downloader = Downloader(store: AssetDownloadStoreMock(), session: session)
        let download = downloader.addDownload(for: .playable(url: Stream.download.url))
        download.suspend()
        await expectEventually(download.state, equals: .suspended)

        download.resume()
        await expectEventually(download.state != .suspended)
    }

    @Test
    func metadata() async {
        let downloader = Downloader(store: AssetDownloadStoreMock(), session: session)
        let download = downloader.addDownload(for: .playable(url: Stream.download.url, metadata: .init(title: "Title"), after: 0.1))
        #expect(download.metadata.title == nil)
        await expectEventually(download.metadata.title, equals: "Title")
        #expect(download.error == nil)
    }

    @Test
    func ignoreMetadataUpdates() async {
        let downloader = Downloader(store: AssetDownloadStoreMock(), session: session)
        let download = downloader.addDownload(
            for: .playable(url: Stream.download.url, metadata: .init(title: "Title1"), updatedWithMetadata: .init(title: "Title2"), interval: 0.1)
        )
        await expectAlways(download.metadata.title == "Title1", during: .milliseconds(200))
    }

    @Test
    func metadataFailure() async {
        let downloader = Downloader(store: AssetDownloadStoreMock(), session: session)
        let download = downloader.addDownload(for: .failing(with: MetadataError()))
        await expectEventually(download.state, equals: .completed)
        #expect(download.progress == 0)
        #expect(download.error != nil)
    }

    @Test
    func metadataFailureInBackground() async {
        let downloader = Downloader(store: AssetDownloadStoreMock(), session: session)
        let download = downloader.addDownload(for: .failingInBackground(with: MetadataError()))
        await expectEventually(download.state, equals: .completed)
        #expect(download.progress == 0)
        #expect(download.error != nil)
    }

    @Test
    func sessionFailure() async {
        let downloader = Downloader(store: AssetDownloadStoreMock(), session: session)
        let download = downloader.addDownload(for: .playable(url: Stream.unavailableDownload.url))
        await expectEventually(download.state, equals: .completed)
        #expect(download.progress == 0)
        #expect(download.error != nil)
        #expect(download.fileUrl == nil)
    }

    @Test
    func removeWhileInitiallyPreparing() {
        let store = AssetDownloadStoreMock()
        let downloader = Downloader(store: store, session: session)
        let download = downloader.addDownload(for: .playable(url: Stream.download.url, after: 0.1))
        #expect(download.state == .preparing)

        download.remove()
        #expect(download.state == .completed)
        #expect(download.size == nil)
        #expect(download.progress == 0)
        #expect(download.error != nil)
        #expect(download.fileUrl == nil)
        #expect(store.downloadRecord(forId: download.id) == nil)
    }

    @Test
    func removeWhileInitiallyRunning() {
        let store = AssetDownloadStoreMock()
        let downloader = Downloader(store: store, session: session)
        let download = downloader.addDownload(for: .playable(url: Stream.download.url))
        #expect(download.state == .running)

        download.remove()
        #expect(download.state == .completed)
        #expect(download.size == nil)
        #expect(download.progress == 0)
        #expect(download.error != nil)
        #expect(download.fileUrl == nil)
        #expect(store.downloadRecord(forId: download.id) == nil)
    }

    @Test
    func removeWhileDownloadingFile() async throws {
        let store = AssetDownloadStoreMock()
        let downloader = Downloader(store: store, session: session)
        let download = downloader.addDownload(for: .playable(url: Stream.download.url))
        await expectEventually(download.fileUrl != nil)
        let fileUrl = try #require(download.fileUrl)

        download.remove()
        #expect(download.state == .completed)
        #expect(download.size == nil)
        #expect(download.progress == 0)
        #expect(download.error != nil)
        #expect(download.fileUrl == nil)
        #expect(store.downloadRecord(forId: download.id) == nil)
        await expectEventually(!FileManager.default.fileExists(atPath: fileUrl.path()))
    }

    @Test
    func removeWhileCompleted() async {
        let store = AssetDownloadStoreMock()
        let downloader = Downloader(store: store, session: session)
        let download = downloader.addDownload(for: .playable(url: Stream.download.url))
        await expectEventually(download.state, equals: .completed)
        #expect(download.fileUrl != nil)

        download.remove()
        await expectEventually(download.state, equals: .completed)
        #expect(download.size == nil)
        #expect(download.progress == 0)
        #expect(download.error != nil)
        #expect(download.fileUrl == nil)
        #expect(store.downloadRecord(forId: download.id) == nil)
    }

    @Test
    func restartWhileCompleted() async throws {
        let store = AssetDownloadStoreMock()
        let downloader = Downloader(store: store, session: session)
        let download = downloader.addDownload(for: .playable(url: Stream.download.url))
        await expectEventually(download.state, equals: .completed)
        let location1 = try #require(download.fileUrl)

        download.restart()
        await expectEventually(download.state, equals: .running)
        #expect(download.progress == 0)
        await expectEventually(download.state, equals: .completed)
        #expect(download.progress == 1)
        let location2 = try #require(download.fileUrl)
        #expect(location1 != location2)
        #expect(store.downloadRecord(forId: download.id) != nil)
        await expectEventually(!FileManager.default.fileExists(atPath: location1.path()))
    }

    @Test
    func removeIgnoresPendingUpdates() async {
        let store = AssetDownloadStoreMock()
        let downloader = Downloader(store: store, session: session)
        let download = downloader.addDownload(for: .playable(url: Stream.download.url))
        #expect(download.state == .running)

        accumulatePendingUpdates()
        download.remove()
        await expectAlways(store.downloadRecord(forId: download.id) == nil && download.error != nil, during: .milliseconds(200))
    }

    @Test
    func restartIgnoresPendingUpdates() async {
        let downloader = Downloader(store: AssetDownloadStoreMock(), session: session)
        let download = downloader.addDownload(for: .playable(url: Stream.download.url, after: 0.5))
        await expectEventually(download.state != .preparing)

        accumulatePendingUpdates()
        download.restart()
        await expectAlways(download.state == .preparing, during: .milliseconds(200))
    }

    @Test
    func restartImmediately() async {
        let store = AssetDownloadStoreMock()
        let downloader = Downloader(store: store, session: session)
        let download = downloader.addDownload(for: .playable(url: Stream.download.url))
        #expect(download.state == .running)
        download.restart()
        await expectEventually(download.state, equals: .running)
        #expect(download.progress == 0)
        await expectEventually(download.state, equals: .completed)
        #expect(download.progress == 1)
        #expect(download.fileUrl != nil)
        #expect(store.downloadRecord(forId: download.id) != nil)
    }

    @Test
    func restartKeepsMetadataIfAvailable() async {
        let store = AssetDownloadStoreMock()
        let downloader = Downloader(store: store, session: session)
        let download = downloader.addDownload(for: .playable(url: Stream.download.url, metadata: .init(title: "Title"), after: 0.1))
        await expectEventually(download.metadata.title, equals: "Title")
        download.restart()
        await expectAlways(download.metadata.title != nil, during: .milliseconds(100))
    }

    @Test
    func restoreRunningWithMissingFile() async throws {
        let store = AssetDownloadStoreMock()
        let input = AssetLoaderMock.Input.playable(url: Stream.download.url)

        let downloader1 = Downloader(store: store, session: session)
        let download1 = downloader1.addDownload(for: input)
        await expectEventually(download1.state, equals: .completed)
        let location1 = try #require(download1.fileUrl)
        try FileManager.default.removeItem(at: location1)

        let downloader2 = Downloader(store: store, session: session)
        let download2 = try #require(downloader2.download(matching: input))
        #expect(download2.state == .completed)
        #expect(download2.progress == 0)
        #expect(download2.error != nil)
        #expect(download2.fileUrl == nil)
    }

    @Test
    func restoreCompleted() async throws {
        let store = AssetDownloadStoreMock()
        let input = AssetLoaderMock.Input.playable(url: Stream.download.url)

        let downloader1 = Downloader(store: store, session: session)
        let download1 = downloader1.addDownload(for: input)
        await expectEventually(download1.state, equals: .completed)
        let location1 = try #require(download1.fileUrl)

        let downloader2 = Downloader(store: store, session: session)
        let download2 = try #require(downloader2.download(matching: input))
        #expect(download2.state == .completed)
        #expect(download2.fileUrl == location1)
        #expect(download2.size != nil)
    }

    @Test
    func restoreFailedWithMissingMetadata() async throws {
        let store = AssetDownloadStoreMock()
        let input = AssetLoaderMock.Input.failing(with: MetadataError())

        let downloader1 = Downloader(store: store, session: session)
        let download1 = downloader1.addDownload(for: input)
        await expectEventually(download1.state, equals: .completed)
        let error1 = try #require(download1.error)
        #expect(download1.fileUrl == nil)

        let downloader2 = Downloader(store: store, session: session)
        let download2 = try #require(downloader2.download(matching: input))
        #expect(download2.state == .completed)
        #expect(download2.size == nil)
        let error2 = try #require(download2.error)
        #expect(error2.localizedDescription == error1.localizedDescription)
        #expect(download1.fileUrl == nil)
    }

    @Test
    func restoreFailedWithMissingFile() async throws {
        let store = AssetDownloadStoreMock()
        let input = AssetLoaderMock.Input.playable(url: Stream.unavailableDownload.url)

        let downloader1 = Downloader(store: store, session: session)
        let download1 = downloader1.addDownload(for: input)
        await expectEventually(download1.state, equals: .completed)
        let error1 = try #require(download1.error)
        #expect(download1.fileUrl == nil)

        let downloader2 = Downloader(store: store, session: session)
        let download2 = try #require(downloader2.download(matching: input))
        #expect(download2.state == .completed)
        #expect(download2.size == nil)
        let error2 = try #require(download2.error)
        #expect(error2.localizedDescription == error1.localizedDescription)
        #expect(download1.fileUrl == nil)
    }

    @Test
    func defaultConfiguration() {
        let downloader = Downloader(store: AssetDownloadStoreMock(), session: session)
        let download = downloader.addDownload(for: .playable(url: Stream.download.url))
        #expect(download.configuration == .default)
    }

    @Test
    func customConfiguration() {
        let configuration = DownloadConfiguration(preferredPeakBitRate: 1012)
        let downloader = Downloader(store: AssetDownloadStoreMock(), session: session)
        let download = downloader.addDownload(for: .playable(url: Stream.download.url), configuration: configuration)
        #expect(download.configuration == configuration)
    }

    @Test
    func identicalConfigurationWhenRestarting() {
        let configuration = DownloadConfiguration(preferredPeakBitRate: 1012)
        let downloader = Downloader(store: AssetDownloadStoreMock(), session: session)
        let download = downloader.addDownload(for: .playable(url: Stream.download.url), configuration: configuration)
        download.restart()
        #expect(download.configuration == configuration)
    }

    @Test
    func updatedConfigurationWhenRestarting() {
        let configuration = DownloadConfiguration(preferredPeakBitRate: 1012)
        let downloader = Downloader(store: AssetDownloadStoreMock(), session: session)
        let download = downloader.addDownload(for: .playable(url: Stream.download.url))
        download.restart(configuration: configuration)
        #expect(download.configuration == configuration)
    }

    @Test
    func deallocationWithManager() throws {
        var downloader: Downloader? = .init(store: AssetDownloadStoreMock(), session: session)
        weak let weakDownload = try #require(downloader?.addDownload(for: .playable(url: Stream.download.url)))
        autoreleasepool {
            downloader = nil
        }
        #expect(weakDownload == nil)
    }

    @Test
    func deallocationOnRemoval() {
        let downloader = Downloader(store: AssetDownloadStoreMock(), session: session)
        weak let weakDownload = downloader.addDownload(for: .playable(url: Stream.download.url))
        autoreleasepool {
            if let weakDownload {
                downloader.removeDownload(weakDownload)
            }
        }
        #expect(weakDownload == nil)
    }
}
#endif
