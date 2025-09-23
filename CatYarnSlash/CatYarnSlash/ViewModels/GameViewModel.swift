//
//  GameViewModel.swift
//  CatYarnSlash
//
//  Created by Jericho Sanchez on 9/23/25.
//

import SwiftUI
import Combine

class GameViewModel: ObservableObject {
    @Published var yarnBalls: [YarnBall] = []
    @Published var bombs: [Bomb] = []
    @Published var powerUps: [PowerUp] = []
    @Published var bottles: [Bottle] = []
    @Published var scratchMarks: [ScratchMark] = []
    @Published var catPaws: [CatPaw] = []
    @Published var score: Int = 0
    @Published var gameStarted: Bool = false
    @Published var timeRemaining: TimeInterval = 60 // 60 seconds
    @Published var bottlesOnShelf: [BottleType] = [.red, .blue, .green] // 3 bottles on shelf
    
    // Power-up states
    @Published var activePowerUps: [PowerUpType: TimeInterval] = [:]
    @Published var gravityMultiplier: Double = 1.0
    @Published var isFrozen: Bool = false
    @Published var pointsMultiplier: Int = 1
    
    private var gameTimer: Timer?
    private var spawnTimer: Timer?
    private var bombSpawnTimer: Timer?
    private var powerUpSpawnTimer: Timer?
    private var bottleFallTimer: Timer?
    private var screenSize: CGSize = .zero
    
    func startGame(screenSize: CGSize) {
        self.screenSize = screenSize
        gameStarted = true
        score = 0
        timeRemaining = 60 // Reset to 60 seconds
        yarnBalls.removeAll()
        bombs.removeAll()
        powerUps.removeAll()
        bottles.removeAll()
        scratchMarks.removeAll()
        activePowerUps.removeAll()
        gravityMultiplier = 1.0
        isFrozen = false
        pointsMultiplier = 1
        bottlesOnShelf = [.red, .blue, .green] // Reset shelf
        
        // Game update timer
        gameTimer = Timer.scheduledTimer(withTimeInterval: 1/60, repeats: true) { _ in
            self.updateGame()
        }
        
        // Yarn ball spawn timer
        spawnTimer = Timer.scheduledTimer(withTimeInterval: 1.5, repeats: true) { _ in
            self.spawnYarnBall()
        }
        
        // Bomb spawn timer (less frequent)
        bombSpawnTimer = Timer.scheduledTimer(withTimeInterval: 8.0, repeats: true) { _ in
            self.spawnBomb()
        }
        
        // Power-up spawn timer
        powerUpSpawnTimer = Timer.scheduledTimer(withTimeInterval: 12.0, repeats: true) { _ in
            self.spawnPowerUp()
        }
        
        // Bottle fall timer
        bottleFallTimer = Timer.scheduledTimer(withTimeInterval: 15.0, repeats: true) { _ in
            self.dropBottle()
        }
    }
    
    func stopGame() {
        gameStarted = false
        gameTimer?.invalidate()
        spawnTimer?.invalidate()
        bombSpawnTimer?.invalidate()
        powerUpSpawnTimer?.invalidate()
        bottleFallTimer?.invalidate()
    }
    
    private func updateGame() {
        // Update timer
        if timeRemaining > 0 {
            timeRemaining -= 1/60
        } else {
            // Game over when timer reaches 0
            stopGame()
            return
        }
        
        // Update power-up timers
        updatePowerUpTimers()
        
        // Update yarn ball positions
        for i in yarnBalls.indices {
            if !isFrozen {
                yarnBalls[i].position.x += yarnBalls[i].velocity.x * (1/60)
                yarnBalls[i].position.y += yarnBalls[i].velocity.y * (1/60)
                
                // Add gravity - reduced for higher trajectory, affected by power-ups
                yarnBalls[i].velocity.y += 250 * gravityMultiplier * (1/60) // gravity
            }
        }
        
        // Update bomb positions
        for i in bombs.indices {
            if !isFrozen {
                bombs[i].position.x += bombs[i].velocity.x * (1/60)
                bombs[i].position.y += bombs[i].velocity.y * (1/60)
                
                // Add gravity - same as yarn balls
                bombs[i].velocity.y += 250 * gravityMultiplier * (1/60) // gravity
            }
        }
        
        // Update power-up positions
        for i in powerUps.indices {
            if !isFrozen {
                powerUps[i].position.x += powerUps[i].velocity.x * (1/60)
                powerUps[i].position.y += powerUps[i].velocity.y * (1/60)
                
                // Add gravity - same as other objects
                powerUps[i].velocity.y += 250 * gravityMultiplier * (1/60) // gravity
            }
        }
        
        // Update bottle positions
        for i in bottles.indices {
            if !isFrozen {
                bottles[i].position.x += bottles[i].velocity.x * (1/60)
                bottles[i].position.y += bottles[i].velocity.y * (1/60)
                
                // Add gravity - same as other objects
                bottles[i].velocity.y += 250 * gravityMultiplier * (1/60) // gravity
            }
        }
        
        // Remove yarn balls that are off screen
        yarnBalls.removeAll { ball in
            ball.position.y > screenSize.height + 100 ||
            ball.position.x < -100 ||
            ball.position.x > screenSize.width + 100
        }
        
        // Remove bombs that are off screen
        bombs.removeAll { bomb in
            bomb.position.y > screenSize.height + 100 ||
            bomb.position.x < -100 ||
            bomb.position.x > screenSize.width + 100
        }
        
        // Remove power-ups that are off screen
        powerUps.removeAll { powerUp in
            powerUp.position.y > screenSize.height + 100 ||
            powerUp.position.x < -100 ||
            powerUp.position.x > screenSize.width + 100
        }
        
        // Remove bottles that are off screen
        bottles.removeAll { bottle in
            bottle.position.y > screenSize.height + 100 ||
            bottle.position.x < -100 ||
            bottle.position.x > screenSize.width + 100
        }
        
        // Fade out scratch marks
        for i in scratchMarks.indices {
            scratchMarks[i].opacity -= 0.02
        }
        scratchMarks.removeAll { $0.opacity <= 0 }
        
        // Clear cat paws after short delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.catPaws.removeAll()
        }
    }
    
    private func spawnYarnBall() {
        let newBall = YarnBall(screenWidth: screenSize.width, screenHeight: screenSize.height)
        yarnBalls.append(newBall)
    }
    
    private func spawnBomb() {
        let newBomb = Bomb(screenWidth: screenSize.width, screenHeight: screenSize.height)
        bombs.append(newBomb)
    }
    
    private func spawnPowerUp() {
        let newPowerUp = PowerUp(screenWidth: screenSize.width, screenHeight: screenSize.height)
        powerUps.append(newPowerUp)
    }
    
    private func dropBottle() {
        // Only drop a bottle if there are bottles on the shelf
        if !bottlesOnShelf.isEmpty {
            let newBottle = Bottle(screenWidth: screenSize.width, screenHeight: screenSize.height)
            bottles.append(newBottle)
            
            // Remove a random bottle from the shelf
            if let randomIndex = bottlesOnShelf.indices.randomElement() {
                bottlesOnShelf.remove(at: randomIndex)
            }
        }
    }
    
    private func updatePowerUpTimers() {
        // Update active power-up timers
        for (powerUpType, timeRemaining) in activePowerUps {
            let newTime = timeRemaining - (1/60)
            if newTime <= 0 {
                // Power-up expired
                deactivatePowerUp(powerUpType)
            } else {
                activePowerUps[powerUpType] = newTime
            }
        }
    }
    
    private func activatePowerUp(_ type: PowerUpType) {
        activePowerUps[type] = type.duration
        
        switch type {
        case .slowGravity:
            gravityMultiplier = 0.3 // Much slower gravity
        case .freeze:
            isFrozen = true
        case .doublePoints:
            pointsMultiplier = 2
        case .shield:
            // Shield prevents bomb damage
            break
        }
    }
    
    private func deactivatePowerUp(_ type: PowerUpType) {
        activePowerUps.removeValue(forKey: type)
        
        switch type {
        case .slowGravity:
            gravityMultiplier = 1.0
        case .freeze:
            isFrozen = false
        case .doublePoints:
            pointsMultiplier = 1
        case .shield:
            break
        }
    }
    
    func handleSlash(from startPoint: CGPoint, to endPoint: CGPoint, isLeftHand: Bool = false) {
        // Add scratch mark
        let scratchMark = ScratchMark(startPoint: startPoint, endPoint: endPoint)
        scratchMarks.append(scratchMark)
        
        // Add cat paw at end point
        let catPaw = CatPaw(position: endPoint, isLeft: isLeftHand)
        catPaws.append(catPaw)
        
        // Check for yarn ball hits
        let lineStart = startPoint
        let lineEnd = endPoint
        
        for i in yarnBalls.indices {
            if !yarnBalls[i].isSlashed {
                let ballCenter = yarnBalls[i].position
                let ballRadius = yarnBalls[i].size / 2
                
                if distanceFromPointToLine(point: ballCenter, lineStart: lineStart, lineEnd: lineEnd) <= ballRadius {
                    yarnBalls[i].isSlashed = true
                    score += 10 * pointsMultiplier
                    
                    // Add explosion effect
                    addExplosionEffect(at: ballCenter)
                }
            }
        }
        
        // Check for bomb hits
        for i in bombs.indices {
            if !bombs[i].isSlashed {
                let bombCenter = bombs[i].position
                let bombRadius = bombs[i].size / 2
                
                if distanceFromPointToLine(point: bombCenter, lineStart: lineStart, lineEnd: lineEnd) <= bombRadius {
                    bombs[i].isSlashed = true
                    
                    // Check if shield is active
                    if !activePowerUps.keys.contains(.shield) {
                        score -= 20 // Deduct points for hitting bomb
                    }
                    
                    // Add explosion effect for bomb
                    addExplosionEffect(at: bombCenter)
                }
            }
        }
        
        // Check for power-up collection
        for i in powerUps.indices {
            if !powerUps[i].isCollected {
                let powerUpCenter = powerUps[i].position
                let powerUpRadius = powerUps[i].size / 2
                
                if distanceFromPointToLine(point: powerUpCenter, lineStart: lineStart, lineEnd: lineEnd) <= powerUpRadius {
                    powerUps[i].isCollected = true
                    activatePowerUp(powerUps[i].type)
                    
                    // Add collection effect
                    addExplosionEffect(at: powerUpCenter)
                }
            }
        }
        
        // Check for bottle collection
        for i in bottles.indices {
            if !bottles[i].isCollected {
                let bottleCenter = bottles[i].position
                let bottleRadius = bottles[i].size / 2
                
                if distanceFromPointToLine(point: bottleCenter, lineStart: lineStart, lineEnd: lineEnd) <= bottleRadius {
                    bottles[i].isCollected = true
                    score += 5 // Points for collecting bottles
                    
                    // Add bottle back to shelf
                    bottlesOnShelf.append(bottles[i].type)
                    
                    // Add collection effect
                    addExplosionEffect(at: bottleCenter)
                }
            }
        }
    }
    
    private func addExplosionEffect(at position: CGPoint) {
        // Add multiple small scratch marks radiating from the hit point
        for _ in 0..<8 {
            let angle = Double.random(in: 0...(2 * .pi))
            let length = CGFloat.random(in: 20...40)
            let endPoint = CGPoint(
                x: position.x + CGFloat(cos(angle)) * length,
                y: position.y + CGFloat(sin(angle)) * length
            )
            let explosionMark = ScratchMark(startPoint: position, endPoint: endPoint)
            scratchMarks.append(explosionMark)
        }
    }
    
    private func distanceFromPointToLine(point: CGPoint, lineStart: CGPoint, lineEnd: CGPoint) -> CGFloat {
        let A = point.x - lineStart.x
        let B = point.y - lineStart.y
        let C = lineEnd.x - lineStart.x
        let D = lineEnd.y - lineStart.y
        
        let dot = A * C + B * D
        let lenSq = C * C + D * D
        
        if lenSq == 0 { return sqrt(A * A + B * B) }
        
        let param = dot / lenSq
        
        let xx: CGFloat
        let yy: CGFloat
        
        if param < 0 {
            xx = lineStart.x
            yy = lineStart.y
        } else if param > 1 {
            xx = lineEnd.x
            yy = lineEnd.y
        } else {
            xx = lineStart.x + param * C
            yy = lineStart.y + param * D
        }
        
        let dx = point.x - xx
        let dy = point.y - yy
        return sqrt(dx * dx + dy * dy)
    }
}
