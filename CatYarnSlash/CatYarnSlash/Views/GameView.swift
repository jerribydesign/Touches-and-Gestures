//
//  GameView.swift
//  CatYarnSlash
//
//  Created by Jericho Sanchez on 9/23/25.
//

import SwiftUI

struct GameView: View {
    @StateObject private var viewModel = GameViewModel()
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background
                LinearGradient(
                    colors: [Color.cyan.opacity(0.3), Color.white.opacity(0.9)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                if !viewModel.gameStarted {
                    // Start Screen
                    VStack(spacing: 30) {
                        Spacer()
                            .frame(height: 50)
                        
                        Text("🐱")
                            .font(.system(size: 100))
                        
                        Text("Cat Yarn Slash")
                            .font(.custom("Chalkduster", size: 36))
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        Text("Use multi-touch to slash yarn balls!")
                            .font(.headline)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.secondary)
                        
                        Button("Start Game") {
                            viewModel.startGame(screenSize: geometry.size)
                        }
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 30)
                        .padding(.vertical, 15)
                        .background(
                            LinearGradient(
                                colors: [Color.orange, Color.orange.opacity(0.7)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .cornerRadius(25)
                    }
                } else {
                    // Game Screen
                    ZStack {
                        // Shelf at the top
                        VStack {
                            HStack(spacing: 15) {
                                ForEach(viewModel.bottlesOnShelf, id: \.self) { bottleType in
                                    VStack(spacing: 2) {
                                        Text(bottleType.icon)
                                            .font(.system(size: 20))
                                        Text(bottleType.icon)
                                            .font(.system(size: 20))
                                    }
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 3)
                                    .background(bottleType.color.opacity(0.3))
                                    .cornerRadius(6)
                                }
                            }
                            .padding(.horizontal, 15)
                            .padding(.vertical, 8)
                            .background(Color.brown.opacity(0.8))
                            .cornerRadius(12)
                            .padding(.top, 5)
                            
                            Spacer()
                        }
                        
                        // Multi-touch overlay
                        MultiTouchView { startPoint, endPoint, isLeftHand in
                            viewModel.handleSlash(from: startPoint, to: endPoint, isLeftHand: isLeftHand)
                        }
                        
                        // Yarn balls
                        ForEach(viewModel.yarnBalls, id: \.id) { ball in
                            Circle()
                                .fill(ball.color)
                                .frame(width: ball.size, height: ball.size)
                                .position(ball.position)
                                .opacity(ball.isSlashed ? 0.3 : 1.0)
                                .scaleEffect(ball.isSlashed ? 0.5 : 1.0)
                                .animation(.easeOut(duration: 0.3), value: ball.isSlashed)
                                .overlay(
                                    // Yarn texture
                                    Circle()
                                        .stroke(ball.color.opacity(0.3), lineWidth: 2)
                                        .position(ball.position)
                                )
                        }
                        
                        // Bombs
                        ForEach(viewModel.bombs, id: \.id) { bomb in
                            ZStack {
                                Circle()
                                    .fill(Color.red)
                                    .frame(width: bomb.size, height: bomb.size)
                                    .position(bomb.position)
                                    .opacity(bomb.isSlashed ? 0.3 : 1.0)
                                    .scaleEffect(bomb.isSlashed ? 0.5 : 1.0)
                                    .animation(.easeOut(duration: 0.3), value: bomb.isSlashed)
                                
                                Text("💣")
                                    .font(.system(size: bomb.size * 0.6))
                                    .position(bomb.position)
                                    .opacity(bomb.isSlashed ? 0.3 : 1.0)
                                    .scaleEffect(bomb.isSlashed ? 0.5 : 1.0)
                                    .animation(.easeOut(duration: 0.3), value: bomb.isSlashed)
                            }
                        }
                        
                        // Power-ups
                        ForEach(viewModel.powerUps, id: \.id) { powerUp in
                            ZStack {
                                Circle()
                                    .fill(powerUp.type.color)
                                    .frame(width: powerUp.size, height: powerUp.size)
                                    .position(powerUp.position)
                                    .opacity(powerUp.isCollected ? 0.3 : 1.0)
                                    .scaleEffect(powerUp.isCollected ? 0.5 : 1.0)
                                    .animation(.easeOut(duration: 0.3), value: powerUp.isCollected)
                                
                                Text(powerUp.type.icon)
                                    .font(.system(size: powerUp.size * 0.6))
                                    .position(powerUp.position)
                                    .opacity(powerUp.isCollected ? 0.3 : 1.0)
                                    .scaleEffect(powerUp.isCollected ? 0.5 : 1.0)
                                    .animation(.easeOut(duration: 0.3), value: powerUp.isCollected)
                            }
                        }
                        
                        // Falling bottles
                        ForEach(viewModel.bottles, id: \.id) { bottle in
                            ZStack {
                                Circle()
                                    .fill(bottle.type.color)
                                    .frame(width: bottle.size, height: bottle.size)
                                    .position(bottle.position)
                                    .opacity(bottle.isCollected ? 0.3 : 1.0)
                                    .scaleEffect(bottle.isCollected ? 0.5 : 1.0)
                                    .animation(.easeOut(duration: 0.3), value: bottle.isCollected)
                                
                                Text(bottle.type.icon)
                                    .font(.system(size: bottle.size * 0.6))
                                    .position(bottle.position)
                                    .opacity(bottle.isCollected ? 0.3 : 1.0)
                                    .scaleEffect(bottle.isCollected ? 0.5 : 1.0)
                                    .animation(.easeOut(duration: 0.3), value: bottle.isCollected)
                            }
                        }
                        
                        // Scratch marks
                        ForEach(viewModel.scratchMarks, id: \.id) { mark in
                            Path { path in
                                path.move(to: mark.startPoint)
                                path.addLine(to: mark.endPoint)
                            }
                            .stroke(Color.white, lineWidth: 4)
                            .opacity(mark.opacity)
                        }
                        
                        // Cat paws
                        ForEach(viewModel.catPaws, id: \.position.x) { paw in
                            Text("🐾")
                                .font(.title)
                                .position(paw.position)
                                .scaleEffect(x: paw.isLeft ? -1 : 1, y: 1)
                                .animation(.easeOut(duration: 0.2), value: paw.position)
                        }
                        
                        // UI Overlay
                        VStack {
                            HStack {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("Score: \(viewModel.score)")
                                        .font(.title3)
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                    
                                    Text("Time: \(Int(viewModel.timeRemaining))")
                                        .font(.subheadline)
                                        .fontWeight(.bold)
                                        .foregroundColor(viewModel.timeRemaining < 10 ? .red : .white) // Red when less than 10 seconds
                                    
                                    // Active power-ups display
                                    if !viewModel.activePowerUps.isEmpty {
                                        HStack(spacing: 6) {
                                            ForEach(Array(viewModel.activePowerUps.keys), id: \.self) { powerUpType in
                                                HStack(spacing: 3) {
                                                    Text(powerUpType.icon)
                                                        .font(.caption2)
                                                    Text("\(Int(viewModel.activePowerUps[powerUpType] ?? 0))")
                                                        .font(.caption2)
                                                        .foregroundColor(.white)
                                                }
                                                .padding(.horizontal, 4)
                                                .padding(.vertical, 2)
                                                .background(powerUpType.color.opacity(0.8))
                                                .cornerRadius(6)
                                            }
                                        }
                                    }
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.black.opacity(0.3))
                                .cornerRadius(15)
                                
                                Spacer()
                                
                                Button("Pause") {
                                    viewModel.stopGame()
                                }
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 10)
                                .background(Color.red.opacity(0.7))
                                .cornerRadius(20)
                            }
                            .padding()
                            
                            Spacer()
                        }
                    }
                }
            }
        }
    }
}
