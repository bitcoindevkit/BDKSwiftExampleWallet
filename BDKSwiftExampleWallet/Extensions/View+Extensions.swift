//
//  View+Extensions.swift
//  BDKSwiftExampleWallet
//
//  Created by Matthew Ramsden on 2/3/25.
//

import Foundation
import SwiftUI

extension View {
    func swipeGesture(perform action: @escaping (SwipeDirection) -> Void) -> some View {
        gesture(
            DragGesture(minimumDistance: 20)
                .onEnded { value in
                    let horizontal = value.translation.width
                    let vertical = value.translation.height

                    if abs(horizontal) > abs(vertical) {
                        if horizontal > 0 {
                            action(.right)
                        } else {
                            action(.left)
                        }
                    }
                }
        )
    }

    /// Reports whether the container this view sits in is shorter than `limit`.
    ///
    /// The height is measured edge to edge: the whole scene, or the whole sheet,
    /// including what lies under the status bar, navigation bars and toolbars.
    /// It follows folds, rotation and window resizing, unlike the device's screen.
    ///
    /// The answer arrives through `action` after the first layout. A screen whose
    /// first frame depends on it reads `GeometryProxy.containerHeight` in its body.
    func onContainerHeight(
        below limit: CGFloat,
        perform action: @escaping (Bool) -> Void
    ) -> some View {
        background {
            Color.clear
                .onGeometryChange(for: Bool.self) { proxy in
                    proxy.size.height < limit
                } action: { isShort in
                    action(isShort)
                }
                .ignoresSafeArea()
        }
    }
}

extension GeometryProxy {
    /// The height of the container around a view that fills it, measured edge to
    /// edge: the whole scene, or the whole sheet, including its safe area.
    ///
    /// Read in a `GeometryReader` at the root of a screen, this is known during the
    /// first layout, so nothing is drawn at the wrong size first.
    var containerHeight: CGFloat {
        size.height + safeAreaInsets.top + safeAreaInsets.bottom
    }
}

enum SwipeDirection {
    case left, right
}
