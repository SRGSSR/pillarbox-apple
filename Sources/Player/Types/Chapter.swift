//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import AVFoundation
import Combine
import UIKit

/// A chapter representation.
public struct Chapter: Codable, Equatable {
    private static let placeholderImage = {
        let rect = CGRect(x: 0, y: 0, width: 16, height: 9)
        let renderer = UIGraphicsImageRenderer(bounds: rect)
        return renderer.image { context in
            UIColor.darkGray.setFill()
            context.fill(rect)
        }
    }()

    /// An identifier for the chapter.
    public let identifier: String?

    /// The chapter title.
    public let title: String?

    /// The source of the image associated with the content.
    public let imageSource: ImageSource

    private let startTimeMs: Int64
    private let endTimeMs: Int64

    /// The time range covered by the chapter.
    public var timeRange: CMTimeRange {
        .init(
            start: .init(value: CMTimeValue(startTimeMs), timescale: 1000),
            end: .init(value: CMTimeValue(endTimeMs), timescale: 1000)
        )
    }

    /// The chapter start date.
    ///
    /// Provide a start date for content whose stream includes date information so that seeking to the chapter is performed by date.
    public let startDate: Date?

    var timedNavigationMarker: AVTimedMetadataGroup {
        .init(
            items: [
                .init(identifier: .commonIdentifierAssetIdentifier, value: identifier),
                .init(identifier: .commonIdentifierTitle, value: title),
                .init(identifier: .commonIdentifierArtwork, value: artworkData),
            ].compactMap(\.self),
            timeRange: timeRange
        )
    }

    private var artworkData: Data? {
        if let data = imageSource.fetchData() {
            return data
        }
        else {
            return Self.placeholderImage.pngData()
        }
    }

    /// Creates a chapter.
    ///
    /// - Parameters:
    ///   - identifier: An identifier for the chapter.
    ///   - title: The chapter title.
    ///   - imageSource: The source of the image associated with the content.
    ///   - timeRange: The time range covered by the chapter.
    ///   - startDate: The chapter start date, if any. Provide it for content whose stream includes date information so
    ///     that seeking to the chapter is performed by date.
    ///
    /// The image should usually be reasonable in size (less than 1000px wide / tall is in general sufficient).
    public init(
        identifier: String? = nil,
        title: String? = nil,
        imageSource: ImageSource = .none,
        timeRange: CMTimeRange,
        startDate: Date? = nil
    ) {
        self.identifier = identifier
        self.title = title
        self.imageSource = imageSource
        self.startTimeMs = timeRange.start.convertScale(1000, method: .default).value
        self.endTimeMs = timeRange.end.convertScale(1000, method: .default).value
        self.startDate = startDate
    }
}

extension Chapter: Identifiable {
    /// A chapter identity.
    public struct ID: Hashable {
        // swiftlint:disable:previous type_name
        let identifier: String?
        let timeRange: CMTimeRange
        let startDate: Date?
    }

    // swiftlint:disable:next missing_docs
    public var id: ID {
        .init(identifier: identifier, timeRange: timeRange, startDate: startDate)
    }
}

extension Chapter {
    func lazyChapterPublisher() -> AnyPublisher<Chapter, Never> {
        imageSource.lazyImageSourcePublisher()
            .map(withImageSource)
            .eraseToAnyPublisher()
    }

    func chapterPublisher() -> AnyPublisher<Chapter, Never> {
        imageSource.imageSourcePublisher()
            .map(withImageSource)
            .eraseToAnyPublisher()
    }

    private func withImageSource(_ imageSource: ImageSource) -> Self {
        .init(identifier: identifier, title: title, imageSource: imageSource, timeRange: timeRange, startDate: startDate)
    }
}
