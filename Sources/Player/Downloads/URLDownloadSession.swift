//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import AVFoundation
import Combine

@available(tvOS, unavailable)
@MainActor
final class URLDownloadSession: NSObject {
    // Only set once at initialization.
    // swiftlint:disable:next implicitly_unwrapped_optional
    nonisolated(unsafe) private var session: AVAssetDownloadURLSession!

    // Store locations separately. If a location was created but not associated with a download, we still need to be able
    // to properly clean associated downloaded data.
    private var locations: [Int: URL] = [:]

    weak var delegate: any DownloadSessionDelegate?

    init(configuration: URLSessionConfiguration) {
        super.init()
        session = AVAssetDownloadURLSession(configuration: configuration, assetDownloadDelegate: self, delegateQueue: .main)
    }
}

@available(tvOS, unavailable)
extension URLDownloadSession: DownloadSession {
    nonisolated func taskPublisher(
        forId id: String,
        asset: Asset,
        configuration: DownloadConfiguration,
        metadata: PlayerMetadata
    ) -> AnyPublisher<URLSessionTask, Never> {
        // Cancel existing tasks first. This avoids:
        //   - Dangling tasks that would still download duplicates of the same content in the background.
        //   - Immediate `willDownloadTo` delegate method call during task creation, which can lead to subtle ordering issues.
        Future { promise in
            // Promises can be fulfilled from any thread but are not marked as `Sendable`.
            nonisolated(unsafe) let promise = promise
            self.tasks(matchingDescription: id) { tasks in
                tasks.forEach { task in
                    task.cancel()
                }
                promise(.success(()))
            }
        }
        .map {
            self.createTask(forId: id, asset: asset, configuration: configuration, metadata: metadata)
        }
        .switchToLatest()
        .eraseToAnyPublisher()
    }

    nonisolated func taskPublisher(matchingId id: String) -> AnyPublisher<URLSessionTask?, Never> {
        Future { promise in
            // Promises can be fulfilled from any thread but are not marked as `Sendable`.
            nonisolated(unsafe) let promise = promise
            self.tasks(matchingDescription: id) { tasks in
                promise(.success(tasks.first))
            }
        }
        .eraseToAnyPublisher()
    }

    nonisolated func cancelTasks(matchingId id: String) {
        tasks(matchingDescription: id) { tasks in
            tasks.forEach { task in
                task.cancel()
            }
        }
    }

    nonisolated private func createTask(
        forId id: String,
        asset: Asset,
        configuration: DownloadConfiguration,
        metadata: PlayerMetadata
    ) -> AnyPublisher<URLSessionTask, Never> {
        let urlAsset = asset.urlAsset()
        return Publishers.CombineLatest(
            urlAsset.preferredMediaSelectionPublisher(),
            urlAsset.mediaSelectionProviderPublisher()
        )
        .map { [session] selection, provider in
            let downloadConfiguration = AVAssetDownloadConfiguration(asset: urlAsset, title: metadata.title ?? id)
            configuration.apply(selection: selection, to: downloadConfiguration, using: provider)
            downloadConfiguration.artworkData = metadata.imageSource.data
            let task = session!.makeAssetDownloadTask(downloadConfiguration: downloadConfiguration)
            task.taskDescription = id
            task.resume()
            return task
        }
        .eraseToAnyPublisher()
    }

    nonisolated private func tasks(matchingDescription description: String, completionHandler: @escaping @Sendable ([URLSessionTask]) -> Void) {
        session.getAllTasks { tasks in
            completionHandler(tasks.filter { $0.taskDescription == description })
        }
    }
}

// Methods are called on the main queue, set as session delegate queue.
@available(tvOS, unavailable)
extension URLDownloadSession: AVAssetDownloadDelegate {
#if os(iOS)
    nonisolated func urlSession(_ session: URLSession, assetDownloadTask: AVAssetDownloadTask, willDownloadTo location: URL) {
        guard let id = assetDownloadTask.taskDescription else { return }
        MainActor.assumeIsolated {
            locations[assetDownloadTask.taskIdentifier] = location
            delegate?.downloadSessionTask(assetDownloadTask, willDownloadToLocation: location, forId: id)
        }
    }

    nonisolated func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: any Error?) {
        guard let id = task.taskDescription else { return }
        MainActor.assumeIsolated {
            if let location = locations.removeValue(forKey: task.taskIdentifier), let package = MoviePackage(location: location) {
                Task {
                    if error == nil {
                        await package.inlineAES128Keys()
                    }
                    else {
                        await package.remove()
                    }
                }
            }
            delegate?.downloadSessionTask(task, didCompleteWithError: error, forId: id)
        }
    }
#endif
}
