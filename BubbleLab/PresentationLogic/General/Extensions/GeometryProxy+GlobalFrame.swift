//
//  GeometryProxy+GlobalFrame.swift
//  BubbleLab
//
//  Created by Danylo Dyachok on 27.11.2026.
//

import SwiftUI

nonisolated extension GeometryProxy {
    /// The frame in screen coordinates, the space the scene layout uses.
    var globalFrame: CGRect {
        frame(in: .global)
    }
}
