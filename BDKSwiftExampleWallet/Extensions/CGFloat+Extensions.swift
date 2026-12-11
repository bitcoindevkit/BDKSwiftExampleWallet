//
//  CGFloat+Extensions.swift
//  BDKSwiftExampleWallet
//
//  Created by Matthew Ramsden on 12/23/24.
//

import CoreGraphics

extension CGFloat {
    /// Screens use their compact layout when their own container is shorter than
    /// this: an iPhone SE, or an iPhone Duo folded or unfolded. Compare it with the
    /// container's size, which follows folds and rotation, not the device's screen.
    static let compactContainerHeight: CGFloat = 700
}
