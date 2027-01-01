//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

/// Returns a comparator checking whether two values are equal within some tolerance.
public func beClose<T>(within tolerance: T) -> (T, T) -> Bool where T: Comparable & SignedNumeric {
    { lhs, rhs in
        abs(lhs - rhs) <= tolerance
    }
}
