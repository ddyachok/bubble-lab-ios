//
//  AccessibilityOrder.swift
//  BubbleLab
//
//  Created by Danylo Dyachok on 26.11.2026.
//

/// Sort priorities that make VoiceOver read the still mode as: the caption, the start button, then Skip.
enum AccessibilityOrder {
    /// «The others will open later», read first.
    static let caption: Double = 3
    /// «Start with yourself».
    static let start: Double = 2
    /// «Skip», read last.
    static let skip: Double = 1
}
