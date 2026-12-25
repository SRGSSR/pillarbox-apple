//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import Combine
import Foundation

struct HTTPError: Error {}

#if os(iOS)
/// Intercepts all requests without ever answering, so that associated tasks run without making progress.
private final class StalledURLProtocol: URLProtocol {
    override static func canInit(with request: URLRequest) -> Bool {
        true
    }

    override static func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {}

    override func stopLoading() {}
}

@MainActor
final class DownloadSessionMock: NSObject {
    private let directoryUrl: URL

    // Only set once at initialization.
    // swiftlint:disable:next implicitly_unwrapped_optional
    nonisolated(unsafe) private var session: URLSession!

    weak var delegate: any DownloadSessionDelegate?

    /// Creates a session.
    ///
    /// - Parameters:
    ///   - name: The session name.
    ///   - isStalled: Set to `true` so that downloads run without ever making progress.
    init(name: String, isStalled: Bool = false) {
        self.directoryUrl = FileManager.default.temporaryDirectory.appendingPathComponent("DownloadSessionMock").appendingPathComponent(name)
        super.init()
        let configuration = URLSessionConfiguration.ephemeral
        if isStalled {
            configuration.protocolClasses = [StalledURLProtocol.self]
        }
        self.session = URLSession(configuration: configuration, delegate: self, delegateQueue: .main)
        createEmptyDirectory()
    }

    private func createEmptyDirectory() {
        try? FileManager.default.removeItem(at: directoryUrl)
        try? FileManager.default.createDirectory(at: directoryUrl, withIntermediateDirectories: true)
    }
}

extension DownloadSessionMock: DownloadSession {
    nonisolated func taskPublisher(
        forId id: String,
        asset: Asset,
        configuration: DownloadConfiguration,
        metadata: PlayerMetadata
    ) -> AnyPublisher<URLSessionTask, Never> {
        Just(createTask(forId: id, asset: asset, metadata: metadata)).eraseToAnyPublisher()
    }

    nonisolated func taskPublisher(matchingId id: String) -> AnyPublisher<URLSessionTask?, Never> {
        Just(nil).eraseToAnyPublisher()
    }

    nonisolated func cancelTasks(matchingId id: String) {}

    nonisolated private func createTask(forId id: String, asset: Asset, metadata: PlayerMetadata) -> URLSessionTask {
        let task = session.downloadTask(with: asset.urlAsset().url)
        task.taskDescription = id
        task.resume()
        return task
    }
}

// Methods are called on the main queue, set as session delegate queue.
extension DownloadSessionMock: URLSessionDownloadDelegate {
    nonisolated private static func error(from task: URLSessionTask) -> Error? {
        guard let httpResponse = task.response as? HTTPURLResponse else { return nil }
        return httpResponse.statusCode >= 400 ? HTTPError() : nil
    }

    nonisolated private static func fileExtension(from task: URLSessionTask) -> String {
        // Files need to be saved with a proper extension to be locally playable
        guard let url = task.originalRequest?.url else { return "mp4" }
        return url.pathExtension
    }

    nonisolated func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: any Error?) {
        guard let id = task.taskDescription else { return }
        MainActor.assumeIsolated {
            delegate?.downloadSessionTask(task, didCompleteWithError: error ?? Self.error(from: task), forId: id)
        }
    }

    nonisolated func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
        guard let id = downloadTask.taskDescription else { return }
        MainActor.assumeIsolated {
            guard let delegate else { return }
            if let error = Self.error(from: downloadTask) {
                delegate.downloadSessionTask(downloadTask, didCompleteWithError: error, forId: id)
            }
            else {
                let destination = directoryUrl.appendingPathComponent(UUID().uuidString).appendingPathExtension(Self.fileExtension(from: downloadTask))
                do {
                    try FileManager.default.moveItem(at: location, to: destination)
                    delegate.downloadSessionTask(downloadTask, willDownloadToLocation: destination, forId: id)
                } catch {
                    delegate.downloadSessionTask(downloadTask, didCompleteWithError: error, forId: id)
                }
            }
        }
    }
}
#endif
