//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import os
import PillarboxCore
import UIKit

/// Information about the device and its system.
struct DeviceInfo: Sendable {
    private static let cache = OSAllocatedUnfairLock<Self?>(initialState: nil)

    let id: String?
    let model: String
    let type: String
    let systemName: String
    let systemVersion: String
    let screenWidth: Int
    let screenHeight: Int

    @MainActor
    private init() {
        id = UIDevice.current.identifierForVendor?.uuidString.lowercased()
        model = Self.deviceModel()
        type = Self.deviceType()
        systemName = UIDevice.current.systemName
        systemVersion = UIDevice.current.systemVersion
        screenWidth = Int(UIScreen.main.nativeBounds.width)
        screenHeight = Int(UIScreen.main.nativeBounds.height)
    }

    private static func deviceModel() -> String {
        var systemInfo = utsname()
        uname(&systemInfo)
        return withUnsafePointer(to: &systemInfo.machine.0) { pointer in
            String(cString: pointer)
        }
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
    /// Loads device information in advance.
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

    /// Returns device information.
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
