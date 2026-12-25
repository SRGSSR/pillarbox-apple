//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import PillarboxCore
import UIKit

/// A single entry-point for analytics conforming to the SRG SSR standards.
///
/// SRG SSR applications must use this singleton to gather analytics. These include:
///
/// - Page views: Which views are presented to the user.
/// - Events: Arbitrary events which need to be recorded (for example, user interaction with a button).
/// - Streaming: Streaming analytics collected with standard `PlayerItemTracker` implementations.
///
/// Before analytics can be gathered the singleton must be started with a configuration suitable for your application.
public class Analytics: @unchecked Sendable {
    /// A configuration for analytics.
    public struct Configuration: Sendable {
        let vendor: Vendor
        let sourceKey: SourceKey
        let appSiteName: String
        let platformIdentifier: String

        /// Creates an analytics configuration.
        ///
        /// Contact our digital analytics team to obtain configuration parameters suitable for your application.
        ///
        /// - Parameters:
        ///   - vendor: The vendor which the application belongs to.
        ///   - sourceKey: The source key.
        ///   - appSiteName: The app/site name.
        ///   - platformIdentifier: The [platform identifier](https://srgssr-ch.atlassian.net/wiki/spaces/RN/pages/2655846518/Reference+tables#Platform_id).
        public init(vendor: Vendor, sourceKey: SourceKey, appSiteName: String, platformIdentifier: String) {
            self.vendor = vendor
            self.sourceKey = sourceKey
            self.appSiteName = appSiteName
            self.platformIdentifier = platformIdentifier
        }
    }

    /// The singleton instance.
    public static let shared = Analytics()

    /// The analytics version.
    public static let version = PackageInfo.version

    var comScoreGlobals: ComScoreGlobals? {
        dataSource?.comScoreGlobals
    }

    private let context = RecursiveLock(initialState: Context())

    private let comScoreService = ComScoreService()
    private let commandersActService = CommandersActService()

    private var dataSource: AnalyticsDataSource? {
        context.withLock(\.dataSource)
    }

    private var delegate: AnalyticsDelegate? {
        context.withLock(\.delegate)
    }

    private init() {}

    /// Starts analytics with the specified configuration.
    ///
    /// - Parameters:
    ///   - configuration: The configuration to use.
    ///   - dataSource: The object that acts as the data source of the analytics.
    ///   - delegate: The object that acts as the delegate of the analytics.
    ///
    /// This method must be called from your `UIApplicationDelegate.application(_:didFinishLaunchingWithOptions:)`
    /// delegate method implementation, otherwise the behavior is undefined.
    ///
    /// The method throws if called more than once.
    @preconcurrency
    @MainActor
    public func start(with configuration: Configuration, dataSource: AnalyticsDataSource? = nil, delegate: AnalyticsDelegate? = nil) throws {
        try context.withLock { context in
            guard !context.isStarted else {
                throw AnalyticsError.alreadyStarted
            }
            context.isStarted = true
            context.dataSource = dataSource
            context.delegate = delegate
        }

        UIViewController.setupViewControllerTracking()

        comScoreService.start(with: configuration, globals: dataSource?.comScoreGlobals)
        commandersActService.start(with: configuration)
    }

    /// Tracks a page view.
    ///
    /// - Parameter commandersActPageView: The Commanders Act page view data.
    public func trackPageView(commandersAct commandersActPageView: CommandersActPageView) {
        commandersActService.trackPageView(
            commandersActPageView.merging(globals: dataSource?.commandersActGlobals)
        )
        delegate?.didTrackPageView(commandersAct: commandersActPageView)
    }

    /// Sends an event.
    ///
    /// - Parameter commandersActEvent: The Commanders Act event data.
    public func sendEvent(commandersAct commandersActEvent: CommandersActEvent) {
        sendCommandersActEvent(commandersActEvent)
        delegate?.didSendEvent(commandersAct: commandersActEvent)
    }
}

extension Analytics {
    func sendCommandersActEvent(_ commandersActEvent: CommandersActEvent) {
        commandersActService.sendEvent(
            commandersActEvent.merging(globals: dataSource?.commandersActGlobals)
        )
    }
}

private extension Analytics {
    struct Context {
        var isStarted = false
        weak var dataSource: AnalyticsDataSource?
        weak var delegate: AnalyticsDelegate?
    }
}
