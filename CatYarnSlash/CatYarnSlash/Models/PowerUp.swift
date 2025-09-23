//
//  PowerUp.swift
//  CatYarnSlash
//
//  Created by Jericho Sanchez on 9/23/25.
//

import SwiftUI

enum PowerUpType: CaseIterable {
    case slowGravity
    case freeze
    case doublePoints
    case shield
    
    var icon: String {
        switch self {
        case .slowGravity: return "🐌"
        case .freeze: return "❄️"
        case .doublePoints: return "💎"
        case .shield: return "🛡️"
        }
    }
    
    var color: Color {
        switch self {
        case .slowGravity: return .blue
        case .freeze: return .cyan
        case .doublePoints: return .yellow
        case .shield: return .green
        }
    }
    
    var duration: TimeInterval {
        switch self {
        case .slowGravity: return 10.0
        case .freeze: return 5.0
        case .doublePoints: return 15.0
        case .shield: return 8.0
        }
    }
}

struct PowerUp {
    let id = UUID()
    var position: CGPoint
    var velocity: CGPoint
    let type: PowerUpType
    let size: CGFloat
    var isCollected: Bool = false
    
    init(screenWidth: CGFloat, screenHeight: CGFloat) {
        // Start from bottom of screen
        self.position = CGPoint(
            x: CGFloat.random(in: 50...(screenWidth - 50)),
            y: screenHeight + 50
        )
        // Random upward velocity - similar to yarn balls
        self.velocity = CGPoint(
            x: CGFloat.random(in: -100...100),
            y: CGFloat.random(in: (-600)...(-400))
        )
        self.type = PowerUpType.allCases.randomElement() ?? .slowGravity
        self.size = CGFloat.random(in: 45...65)
    }
}
