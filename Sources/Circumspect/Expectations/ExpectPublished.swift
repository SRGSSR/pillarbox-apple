//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Combine
import XCTest

public extension XCTestCase {
    /// Collects values emitted by a publisher during some time interval and matches them against an expected result.
    func expectPublished<P, T>(
        values: [T],
        from publisher: P,
        to satisfy: @escaping (P.Output, T) -> Bool,
        during interval: DispatchTimeInterval = .seconds(20),
        file: StaticString = #filePath,
        line: UInt = #line,
        while executing: (() -> Void)? = nil
    ) where P: Publisher {
        expectPublished(
            next: false,
            values: values,
            from: publisher,
            to: satisfy,
            during: interval,
            assertDescription: { AssertDescription.difference(expected: $0, actual: $1) },
            file: file,
            line: line,
            while: executing
        )
    }

    /// Collects values emitted by a publisher during some time interval and matches them against an expected result.
    func expectEqualPublished<P>(
        values: [P.Output],
        from publisher: P,
        during interval: DispatchTimeInterval = .seconds(20),
        file: StaticString = #filePath,
        line: UInt = #line,
        while executing: (() -> Void)? = nil
    ) where P: Publisher, P.Output: Equatable {
        expectPublished(
            next: false,
            values: values,
            from: publisher,
            to: ==,
            during: interval,
            assertDescription: { AssertDescription.difference(expected: $0, actual: $1) },
            file: file,
            line: line,
            while: executing
        )
    }

    /// Collects values emitted by a publisher during some time interval and matches them against an expected result.
    func expectSimilarPublished<P>(
        values: [P.Output],
        from publisher: P,
        during interval: DispatchTimeInterval = .seconds(20),
        file: StaticString = #filePath,
        line: UInt = #line,
        while executing: (() -> Void)? = nil
    ) where P: Publisher, P.Output: Similar {
        expectPublished(
            next: false,
            values: values,
            from: publisher,
            to: ~~,
            during: interval,
            assertDescription: { AssertDescription.difference(expected: $0, actual: $1) },
            file: file,
            line: line,
            while: executing
        )
    }

    /// Collects values emitted by a publisher during some time interval and matches them against an expected result,
    /// ignoring the first value.
    ///
    /// Useful when testing publishers which automatically deliver a non-relevant stored value upon subscription.
    func expectPublishedNext<P, T>(
        values: [T],
        from publisher: P,
        to satisfy: @escaping (P.Output, T) -> Bool,
        during interval: DispatchTimeInterval = .seconds(20),
        file: StaticString = #filePath,
        line: UInt = #line,
        while executing: (() -> Void)? = nil
    ) where P: Publisher {
        expectPublished(
            next: true,
            values: values,
            from: publisher,
            to: satisfy,
            during: interval,
            assertDescription: { AssertDescription.difference(expected: $0, actual: $1) },
            file: file,
            line: line,
            while: executing
        )
    }

    /// Collects values emitted by a publisher during some time interval and matches them against an expected result,
    /// ignoring the first value.
    ///
    /// Useful when testing publishers which automatically deliver a non-relevant stored value upon subscription.
    func expectEqualPublishedNext<P>(
        values: [P.Output],
        from publisher: P,
        during interval: DispatchTimeInterval = .seconds(20),
        file: StaticString = #filePath,
        line: UInt = #line,
        while executing: (() -> Void)? = nil
    ) where P: Publisher, P.Output: Equatable {
        expectPublished(
            next: true,
            values: values,
            from: publisher,
            to: ==,
            during: interval,
            assertDescription: { AssertDescription.difference(expected: $0, actual: $1) },
            file: file,
            line: line,
            while: executing
        )
    }

    /// Collects values emitted by a publisher during some time interval and matches them against an expected result,
    /// ignoring the first value.
    ///
    /// Useful when testing publishers which automatically deliver a non-relevant stored value upon subscription.
    func expectSimilarPublishedNext<P>(
        values: [P.Output],
        from publisher: P,
        during interval: DispatchTimeInterval = .seconds(20),
        file: StaticString = #filePath,
        line: UInt = #line,
        while executing: (() -> Void)? = nil
    ) where P: Publisher, P.Output: Similar {
        expectPublished(
            next: true,
            values: values,
            from: publisher,
            to: ~~,
            during: interval,
            assertDescription: { AssertDescription.difference(expected: $0, actual: $1) },
            file: file,
            line: line,
            while: executing
        )
    }

    private func expectPublished<P, T>(
        next: Bool,
        values: [T],
        from publisher: P,
        to satisfy: @escaping (P.Output, T) -> Bool,
        during interval: DispatchTimeInterval = .seconds(20),
        assertDescription: ([T], [P.Output]) -> String,
        file: StaticString = #filePath,
        line: UInt = #line,
        while executing: (() -> Void)? = nil
    ) where P: Publisher {
        precondition(!values.isEmpty)
        var actualValues = collectOutput(from: publisher, during: interval, while: executing)
        if next, !actualValues.isEmpty {
            actualValues.removeFirst()
        }
        let assertExpression = {
            guard actualValues.count == values.count else { return false }
            return zip(actualValues, values).allSatisfy { satisfy($0, $1) }
        }()
        // swiftlint:disable:next prefer_nimble
        XCTAssert(
            assertExpression,
            assertDescription(values, actualValues),
            file: file,
            line: line
        )
    }
}
