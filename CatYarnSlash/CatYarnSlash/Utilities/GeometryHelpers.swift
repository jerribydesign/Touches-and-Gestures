//
//  GeometryHelpers.swift
//  CatYarnSlash
//
//  Created by Jericho Sanchez on 9/23/25.
//

import SwiftUI

extension CGPoint {
    func distance(to point: CGPoint) -> CGFloat {
        return sqrt(pow(x - point.x, 2) + pow(y - point.y, 2))
    }
}

extension Color {
    static var randomYarnColor: Color {
        let colors: [Color] = [.red, .blue, .green, .yellow, .purple, .orange, .pink]
        return colors.randomElement() ?? .red
    }
}
