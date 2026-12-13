//
//  MotionTokens.swift
//  BubbleLab
//
//  Created by Danylo Dyachok on 27.11.2026.
//

import SwiftUI

/// Durations and curves shared by the interface.
enum MotionTokens {
    /// The main curve, `cubic-bezier(0.22, 1, 0.36, 1)`: a quick start that settles softly.
    static let main = Animation.timingCurve(0.22, 1, 0.36, 1, duration: 0.3)
    /// The curve for something appearing, `cubic-bezier(0.16, 1, 0.3, 1)`, used with `softAppear`.
    static let appear = Animation.timingCurve(0.16, 1, 0.3, 1, duration: 0.6)
    /// Swapping one screen for another.
    static let screenChange = main
    /// Text appearing letter by letter.
    static let reveal = Animation.smooth(duration: 0.7)
    /// Text leaving when the user takes over.
    static let dismiss = Animation.easeOut(duration: 0.15)
    /// A dissolve between the running scene and the still bubble when a setting changes.
    static let modeChange = main
}

extension AnyTransition {
    /// The entrance: fades in while rising 12 pt and growing from 97 %.
    static var softAppear: AnyTransition {
        .opacity
            .combined(with: .offset(y: 12))
            .combined(with: .scale(scale: 0.97))
    }
}
