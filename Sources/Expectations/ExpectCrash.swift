//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Testing

#if os(iOS)
import CwlPreconditionTesting
#endif

public extension Trait where Self == ConditionTrait {
    /// Skips a test using `expectCrash(sourceLocation:in:)` on platforms where crashes cannot be caught.
    ///
    /// Swift Testing exit tests are not available on iOS and tvOS. Crashes can still be caught reliably on iOS, but not
    /// on tvOS when a debugger is attached.
    static var requiresCrashSupport: Self {
#if os(iOS)
        .enabled(if: true)
#else
        .disabled("Crashes cannot be caught on this platform")
#endif
    }
}

/// Expects a block to crash, for example because of an unsatisfied precondition.
///
/// Tests calling this function must have the `requiresCrashSupport` trait.
public func expectCrash(sourceLocation: SourceLocation = #_sourceLocation, in block: @escaping () -> Void) {
#if os(iOS)
    if catchBadInstruction(in: block) == nil {
        Issue.record("Expected a crash", sourceLocation: sourceLocation)
    }
#else
    Issue.record("Crashes cannot be caught on this platform", sourceLocation: sourceLocation)
#endif
}
