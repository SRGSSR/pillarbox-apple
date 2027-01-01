//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxCore

import Combine
import Foundation
import PillarboxExpectations
import Testing

@MainActor
struct DispatchPublisherTests {
    @Test
    func receiveOnMainThreadFromMainThread() {
        var value = 0
        let cancellable = Just(3)
            .receiveOnMainThread()
            .sink { i in
                #expect(Thread.isMainThread)
                value = i
            }
        #expect(value == 3)
        withExtendedLifetime(cancellable) {}
    }

    @Test
    func receiveOnMainThreadFromBackgroundThread() async {
        var value = 0
        let cancellable = Just(3)
            .receive(on: DispatchQueue(label: "com.srgssr.pillarbox-tests"))
            .receiveOnMainThread()
            .sink { i in
                #expect(Thread.isMainThread)
                value = i
            }
        #expect(value == 0)
        await expectEventually(value, equals: 3)
        withExtendedLifetime(cancellable) {}
    }

    @Test
    func standardReceiveOnMainThreadFromMainThread() async {
        var value = 0
        let cancellable = Just(3)
            .receive(on: DispatchQueue.main)
            .sink { i in
                #expect(Thread.isMainThread)
                value = i
            }
        #expect(value == 0)
        await expectEventually(value, equals: 3)
        withExtendedLifetime(cancellable) {}
    }

    @Test
    func standardReceiveOnMainThreadFromBackgroundThread() async {
        var value = 0
        let cancellable = Just(3)
            .receive(on: DispatchQueue(label: "com.srgssr.pillarbox-tests"))
            .receive(on: DispatchQueue.main)
            .sink { i in
                #expect(Thread.isMainThread)
                value = i
            }
        #expect(value == 0)
        await expectEventually(value, equals: 3)
        withExtendedLifetime(cancellable) {}
    }

    @Test
    func receiveOnMainThreadReceivesAllOutputFromMainThread() async {
        let publisher = [1, 2, 3].publisher
            .receiveOnMainThread()
        await expectOnlyEqualPublished(values: [1, 2, 3], from: publisher)
    }

    @Test
    func receiveOnMainThreadReceivesAllOutputFromBackgroundThreads() async {
        let publisher = [1, 2, 3].publisher
            .receive(on: DispatchQueue(label: "com.srgssr.pillarbox-tests"))
            .receiveOnMainThread()
        await expectOnlyEqualPublished(values: [1, 2, 3], from: publisher)
    }

    @Test
    func delayIfNeededOutputOrderingWithNonZeroDelay() async {
        let delayedPublisher = [1, 2, 3].publisher
            .delayIfNeeded(for: 0.1, scheduler: DispatchQueue.main)
        let subject = CurrentValueSubject<Int, Never>(0)
        await expectAtLeastEqualPublished(values: [0, 1, 2, 3], from: Publishers.Merge(delayedPublisher, subject))
    }

    @Test
    func delayIfNeededOutputOrderingWithZeroDelay() async {
        let delayedPublisher = [1, 2, 3].publisher
            .delayIfNeeded(for: 0, scheduler: DispatchQueue.main)
        let subject = CurrentValueSubject<Int, Never>(0)
        await expectAtLeastEqualPublished(values: [1, 2, 3, 0], from: Publishers.Merge(delayedPublisher, subject))
    }
}
