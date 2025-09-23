//
//  YarnBall.swift
//  CatYarnSlash
//
//  Created by Jericho Sanchez on 9/23/25.
//

import SwiftUI

struct YarnBall {
    let id = UUID()
    var position: CGPoint
    var velocity: CGPoint
    let color: Color
    let size: CGFloat
    var isSlashed: Bool = false
    
    static let colors: [Color] = [.red, .blue, .green, .yellow, .purple, .orange, .pink]
    
    init(screenWidth: CGFloat, screenHeight: CGFloat) {
        // Start from bottom of screen
        self.position = CGPoint(
            x: CGFloat.random(in: 50...(screenWidth - 50)),
            y: screenHeight + 50
        )
        // Random upward velocity - increased for higher trajectory
        self.velocity = CGPoint(
            x: CGFloat.random(in: -100...100),
            y: CGFloat.random(in: (-600)...(-400))
        )
        self.color = YarnBall.colors.randomElement() ?? .red
        self.size = CGFloat.random(in: 40...80)
    }
}
