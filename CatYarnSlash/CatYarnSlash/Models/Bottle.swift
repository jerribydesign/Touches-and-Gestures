//
//  Bottle.swift
//  CatYarnSlash
//
//  Created by Jericho Sanchez on 9/23/25.
//

import SwiftUI

enum BottleType: CaseIterable {
    case red
    case blue
    case green
    
    var color: Color {
        switch self {
        case .red: return .red
        case .blue: return .blue
        case .green: return .green
        }
    }
    
    var icon: String {
        switch self {
        case .red: return "🍷"
        case .blue: return "🧪"
        case .green: return "🍾"
        }
    }
}

struct Bottle {
    let id = UUID()
    var position: CGPoint
    var velocity: CGPoint
    let type: BottleType
    let size: CGFloat
    var isCollected: Bool = false
    
    init(screenWidth: CGFloat, screenHeight: CGFloat) {
        // Start from top of screen (shelf area)
        self.position = CGPoint(
            x: CGFloat.random(in: 50...(screenWidth - 50)),
            y: 80 // Shelf height
        )
        // Fall straight down
        self.velocity = CGPoint(
            x: CGFloat.random(in: -20...20), // Slight horizontal drift
            y: CGFloat.random(in: 200...400) // Falling speed
        )
        self.type = BottleType.allCases.randomElement() ?? .red
        self.size = CGFloat.random(in: 30...45)
    }
}
