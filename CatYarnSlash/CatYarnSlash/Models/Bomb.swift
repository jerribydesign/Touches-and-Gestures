//
//  Bomb.swift
//  CatYarnSlash
//
//  Created by Jericho Sanchez on 9/23/25.
//

import SwiftUI

struct Bomb {
    let id = UUID()
    var position: CGPoint
    var velocity: CGPoint
    let size: CGFloat
    var isSlashed: Bool = false
    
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
        self.size = CGFloat.random(in: 50...70)
    }
}
