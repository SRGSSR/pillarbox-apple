//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Foundation

/// Information about a download's size.
@available(tvOS, unavailable)
public struct DownloadSize: Equatable, Sendable {
    // Formatters are not thread-safe and therefore not shared.
    private static var fileSizeFormatter: ByteCountFormatter {
        let formatter = ByteCountFormatter()
        formatter.countStyle = .file
        return formatter
    }

    /// The completed size, in bytes.
    public let completed: Int64

    /// The total size, in bytes.
    public let total: Int64

    var fractionCompleted: Double {
        Double(completed) / Double(total)
    }

    /// A human-readable description of the download size.
    public var localizedDescription: String {
        if completed != total {
            return String(
                localized: "\(Self.formattedByteCount(completed)) of \(Self.formattedByteCount(total))",
                bundle: .module,
                comment: "Formatted size description (completed/total)"
            )
        }
        else {
            return Self.formattedByteCount(completed)
        }
    }

    init?(completed: Int64, total: Int64) {
        guard total > 0 else { return nil }
        self.completed = completed.clamped(to: 0...total)
        self.total = total
    }

    init?(total: Int64) {
        self.init(completed: total, total: total)
    }

    init?(url: URL) {
        guard url.isFileURL else { return nil }
        if let fileSize = Self.fileSize(for: url) {
            self.init(total: Int64(fileSize))
        }
        else if let enumerator = FileManager.default.enumerator(at: url, includingPropertiesForKeys: [.fileSizeKey]) {
            let total = enumerator.allObjects
                .reduce(into: 0) { totalSize, object in
                    guard let url = object as? URL, let fileSize = Self.fileSize(for: url) else { return }
                    totalSize += fileSize
                }
            self.init(total: Int64(total))
        }
        else {
            return nil
        }
    }

    private static func fileSize(for url: URL) -> Int? {
        try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize
    }

    private static func formattedByteCount(_ byteCount: Int64) -> String {
        fileSizeFormatter.string(fromByteCount: byteCount)
    }
}
