//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import os
import PillarboxCore
import TCServerSide

private final class UnprotectedCommandersActService {
    private var serverSide: ServerSide?
    private var vendor: Vendor?

    @MainActor
    private static func serverSide(with configuration: Analytics.Configuration) -> ServerSide {
        let serverSideConfiguration = TCServerSideConfiguration(
            siteID: 3666,
            sourceKey: configuration.sourceKey.rawValue,
            runInBackground: true,
            waitForUserAgent: true
        )
        let serverSide = ServerSide(configuration: serverSideConfiguration)
        serverSide.addPermanentData("app_library_version", withValue: Analytics.version)
        serverSide.addPermanentData("navigation_app_site_name", withValue: configuration.appSiteName)
        serverSide.addPermanentData("platform_id", withValue: configuration.platformIdentifier)
        serverSide.addPermanentData("navigation_device", withValue: device)
        serverSide.addPermanentData("vector_id", withValue: vectorIdentifier)
        return serverSide
    }

    @MainActor
    func start(with configuration: Analytics.Configuration) {
        vendor = configuration.vendor
        serverSide = Self.serverSide(with: configuration)

        // Use the legacy V4 identifier as unique identifier in V5.
        TCDevice.sharedInstance().sdkID = TCPredefinedVariables.sharedInstance().uniqueIdentifier()
        TCPredefinedVariables.sharedInstance().useLegacyUniqueIDForAnonymousID()
    }

    func trackPageView(_ pageView: CommandersActPageView) {
        guard let serverSide, let event = TCPageViewEvent(type: pageView.type) else { return }
        pageView.allLabels().forEach { key, value in
            event.addAdditionalProperty(key, withStringValue: value)
        }
        event.pageName = pageView.name
        event.addNonBlankAdditionalProperty("navigation_property_type", withStringValue: "app")
        event.addNonBlankAdditionalProperty("content_bu_owner", withStringValue: vendor?.rawValue)
        pageView.levels.enumerated().forEach { index, level in
            guard index < 8 else { return }
            event.addNonBlankAdditionalProperty("navigation_level_\(index + 1)", withStringValue: level)
        }
        AnalyticsListener.capture(event)
        serverSide.execute(event)
    }

    func sendEvent(_ event: CommandersActEvent) {
        guard let serverSide, let customEvent = TCCustomEvent(name: event.name) else { return }
        event.allLabels().forEach { key, value in
            customEvent.addNonBlankAdditionalProperty(key, withStringValue: value)
        }
        AnalyticsListener.capture(customEvent)
        serverSide.execute(customEvent)
    }
}

final class CommandersActService: Sendable {
    private let service = OSAllocatedUnfairLock(uncheckedState: UnprotectedCommandersActService())

    @MainActor
    func start(with configuration: Analytics.Configuration) {
        service.withLockUnchecked { service in
            service.start(with: configuration)
        }
    }

    func trackPageView(_ pageView: CommandersActPageView) {
        service.withLockUnchecked { service in
            service.trackPageView(pageView)
        }
    }

    func sendEvent(_ event: CommandersActEvent) {
        service.withLockUnchecked { service in
            service.sendEvent(event)
        }
    }
}

private extension UnprotectedCommandersActService {
    @MainActor static let device = {
        guard !ProcessInfo.processInfo.isRunningOnMac else { return "desktop" }
        switch UIDevice.current.userInterfaceIdiom {
        case .phone:
            return "phone"
        case .pad:
            return "tablet"
        case .tv:
            return "tvbox"
        default:
            return "phone"
        }
    }()

    @MainActor static let vectorIdentifier = {
        guard !ProcessInfo.processInfo.isRunningOnMac else { return "desktop.macos" }
        switch UIDevice.current.userInterfaceIdiom {
        case .tv:
            return "tv.tvos"
        default:
            return "mobile.ios"
        }
    }()
}
