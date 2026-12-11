//
//  CGFloat+Extensions.swift
//  BDKSwiftExampleWallet
//
//  Created by Matthew Ramsden on 12/23/24.
//

import CoreGraphics

extension CGFloat {
    /// Screens use their compact layout when their container (the whole scene, or
    /// the whole sheet) is shorter than this: an iPhone SE, or an iPhone Duo folded
    /// or unfolded. Read the container with `GeometryProxy.containerHeight` or
    /// `onContainerHeight(below:perform:)`, which follow folds and rotation, not
    /// the device's screen.
    static let compactContainerHeight: CGFloat = 700
}
