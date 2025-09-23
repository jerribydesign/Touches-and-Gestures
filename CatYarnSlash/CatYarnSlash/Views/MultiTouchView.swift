//
//  MultiTouchView.swift
//  CatYarnSlash
//
//  Created by Jericho Sanchez on 9/23/25.
//

import SwiftUI
import UIKit

struct MultiTouchView: UIViewRepresentable {
    let onSlash: (CGPoint, CGPoint, Bool) -> Void
    
    func makeUIView(context: Context) -> MultiTouchUIView {
        let view = MultiTouchUIView()
        view.onSlash = onSlash
        return view
    }
    
    func updateUIView(_ uiView: MultiTouchUIView, context: Context) {}
}

class MultiTouchUIView: UIView {
    var onSlash: ((CGPoint, CGPoint, Bool) -> Void)?
    private var activeTouches: [UITouch: CGPoint] = [:]
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        isMultipleTouchEnabled = true
        backgroundColor = UIColor.clear
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            let location = touch.location(in: self)
            activeTouches[touch] = location
        }
    }
    
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            let currentLocation = touch.location(in: self)
            if let previousLocation = activeTouches[touch] {
                // Determine if this is left or right hand based on screen position
                let isLeftHand = currentLocation.x < bounds.width / 2
                onSlash?(previousLocation, currentLocation, isLeftHand)
            }
            activeTouches[touch] = currentLocation
        }
    }
    
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            activeTouches.removeValue(forKey: touch)
        }
    }
    
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            activeTouches.removeValue(forKey: touch)
        }
    }
}
