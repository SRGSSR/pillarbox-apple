//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import os
import PillarboxCore
import UIKit

/// Device information, whose retrieval requires main thread access.
struct DeviceInfo: Sendable {
    private static let cache = OSAllocatedUnfairLock<Self?>(initialState: nil)

    let id: String?
    let type: String
    let systemName: String
    let systemVersion: String
    let screenWidth: Int
    let screenHeight: Int

    @MainActor
    private init() {
        id = UIDevice.current.identifierForVendor?.uuidString.lowercased()
        type = Self.deviceType()
        systemName = UIDevice.current.systemName
        systemVersion = UIDevice.current.systemVersion
        screenWidth = Int(UIScreen.main.nativeBounds.width)
        screenHeight = Int(UIScreen.main.nativeBounds.height)
    }

    @MainActor
    private static func deviceType() -> String {
        guard !ProcessInfo.processInfo.isRunningOnMac else { return "Computer" }
        switch UIDevice.current.userInterfaceIdiom {
        case .pad:
            return "Tablet"
        case .tv:
            return "TV"
        case .vision:
            return "Headset"
        default:
            return "Phone"
        }
    }

    @MainActor
    @discardableResult
    private static func load() -> Self {
        let info = Self()
        cache.withLock { $0 = info }
        return info
    }
}

extension DeviceInfo {
    /// Loads information in advance so that it can later be retrieved from a background thread without waiting.
    static func preload() {
        if Thread.isMainThread {
            MainActor.assumeIsolated {
                _ = load()
            }
        }
        else {
            DispatchQueue.main.async {
                load()
            }
        }
    }

    /// Returns device information. Can be called from any thread.
    static func current() -> Self {
        if let info = cache.withLock(\.self) {
            return info
        }
        else if Thread.isMainThread {
            return MainActor.assumeIsolated { load() }
        }
        else {
            return DispatchQueue.main.sync { load() }
        }
    }
}
