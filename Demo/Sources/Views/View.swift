//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import SwiftUI

private struct PulseSymbolEffect17: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 17, tvOS 17, *) {
            content
                .symbolEffect(.pulse)
        }
        else {
            content
        }
    }
}

private struct ScaleEffect17: ViewModifier {
    let scale: CGFloat

    func body(content: Content) -> some View {
        if #available(iOS 17, tvOS 17, *) {
            content
                .scaleEffect(scale)
        }
        else {
            content
        }
    }
}

private struct ScrollClipDisabled17: ViewModifier {
    let isDisabled: Bool

    init(_ isDisabled: Bool) {
        self.isDisabled = isDisabled
    }

    func body(content: Content) -> some View {
        Group {
            if #available(iOS 17, tvOS 17, *) {
                content
                    .scrollClipDisabled(isDisabled)
            }
            else {
                content
            }
        }
    }
}

private struct ChangeSensoryFeedback17<T>: ViewModifier where T: Equatable {
    let trigger: T

    func body(content: Content) -> some View {
        if #available(iOS 17, tvOS 17, *) {
            content
                .sensoryFeedback(.increase, trigger: trigger)
        }
        else {
            content
        }
    }
}

#if os(iOS)
private struct SectionIndexLabel26: ViewModifier {
    let label: String

    func body(content: Content) -> some View {
        if #available(iOS 26, *) {
            content
                .sectionIndexLabel(label)
        }
        else {
            content
        }
    }
}

private struct ListSectionIndexVisibility26: ViewModifier {
    let visibility: Visibility

    func body(content: Content) -> some View {
        if #available(iOS 26, *) {
            content
                .listSectionIndexVisibility(visibility)
        }
        else {
            content
        }
    }
}
#endif

extension View {
    func animation<V1, V2>(_ animation: Animation?, values v1: V1, _ v2: V2) -> some View where V1: Equatable, V2: Equatable {
        self.animation(animation, value: v1)
            .animation(animation, value: v2)
    }

    func tracked(name: String, levels: [String] = []) -> some View {
        tracked(commandersAct: .init(name: name, type: "content", levels: levels))
    }

    func pulseSymbolEffect17() -> some View {
        modifier(PulseSymbolEffect17())
    }

    func scaleEffect17(_ scale: CGFloat) -> some View {
        modifier(ScaleEffect17(scale: scale))
    }

    func scrollClipDisabled17(_ disabled: Bool = true) -> some View {
        modifier(ScrollClipDisabled17(disabled))
    }

    func changeSensoryFeedback17<T>(trigger: T) -> some View where T: Equatable {
        modifier(ChangeSensoryFeedback17(trigger: trigger))
    }

#if os(iOS)
    func sectionIndexLabel26(_ label: String) -> some View {
        modifier(SectionIndexLabel26(label: label))
    }

    func listSectionIndexVisibility26(_ visibility: Visibility) -> some View {
        modifier(ListSectionIndexVisibility26(visibility: visibility))
    }
#endif
}

extension View {
    func headerStyle() -> some View {
#if os(tvOS)
        font(.headline)
            .foregroundStyle(.gray)
            .fontWeight(.semibold)
            .padding(20)
#else
        self
#endif
    }
}

extension View {
    @ContentBuilder
    func topBarStyle(_ apply: Bool = true) -> some View {
        if apply {
            padding(.horizontal)
                .frame(minHeight: 35)
        }
        else {
            self
        }
    }
}
