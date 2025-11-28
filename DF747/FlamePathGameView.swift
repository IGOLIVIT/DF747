//
//  FlamePathGameView.swift
//  DF747
//

import SwiftUI

struct FlamePathGameView: View {
    @EnvironmentObject var gameData: GameDataManager
    @Environment(\.dismiss) var dismiss
    
    @State private var gameState: GameState = .ready
    @State private var currentRow = 0
    @State private var score = 0
    @State private var correctTaps = 0
    @State private var totalTaps = 0
    @State private var timeRemaining: Double = 3.0
    @State private var rows: [RowData] = []
    @State private var timer: Timer?
    @State private var gameStartTime: Date?
    @State private var showSummary = false
    @State private var isPaused = false
    @State private var showQuitConfirmation = false
    
    enum GameState {
        case ready, playing, paused, gameOver
    }
    
    struct RowData: Identifiable {
        let id = UUID()
        let safeTileIndex: Int
        var completed = false
    }
    
    let maxRows = 20
    
    var timePerRow: Double {
        switch gameData.flamePathDifficulty {
        case .easy: return 4.0
        case .normal: return 3.0
        case .hard: return 2.0
        }
    }
    
    var body: some View {
        ZStack {
            Color("EHBackgroundDark")
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                // Header
                VStack(spacing: 8) {
                    Text("Flame Path Sprint")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(.white)
                    
                    if gameState == .ready {
                        Text("Tap the safe ember tile in each row before time runs out")
                            .font(.system(size: 15, weight: .regular))
                            .foregroundColor(.white.opacity(0.8))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 30)
                    }
                }
                .padding(.top, 20)
                
                if gameState == .playing || gameState == .paused {
                    // Game controls
                    HStack(spacing: 12) {
                        Button(action: { showQuitConfirmation = true }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 28))
                                .foregroundColor(.white.opacity(0.7))
                        }
                        
                        Spacer()
                        
                        Button(action: togglePause) {
                            Image(systemName: isPaused ? "play.circle.fill" : "pause.circle.fill")
                                .font(.system(size: 28))
                                .foregroundColor(Color("EHPrimaryOrange"))
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 8)
                    
                    // Time bar
                    VStack(spacing: 8) {
                        HStack {
                            Text("Row \(currentRow + 1)/\(maxRows)")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.white)
                            Spacer()
                            Text("Score: \(score)")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(Color("EHPrimaryOrange"))
                        }
                        .padding(.horizontal, 20)
                        
                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color("EHCardSurface"))
                                    .frame(height: 8)
                                
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(timeRemaining > 1.0 ? Color("EHAccentGreen") : Color("EHPrimaryOrange"))
                                    .frame(width: geometry.size.width * (timeRemaining / timePerRow), height: 8)
                                    .animation(.linear(duration: 0.1), value: timeRemaining)
                            }
                        }
                        .frame(height: 8)
                        .padding(.horizontal, 20)
                    }
                }
                
                Spacer()
                
                // Game Area
                if gameState == .ready {
                    VStack(spacing: 20) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 80))
                            .foregroundColor(Color("EHPrimaryOrange"))
                            .padding(.bottom, 10)
                        
                        // Difficulty selector
                        VStack(spacing: 12) {
                            Text("Difficulty")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.white.opacity(0.8))
                            
                            HStack(spacing: 12) {
                                ForEach(DifficultyLevel.allCases, id: \.self) { difficulty in
                                    Button(action: {
                                        gameData.flamePathDifficulty = difficulty
                                    }) {
                                        Text(difficulty.displayName)
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundColor(gameData.flamePathDifficulty == difficulty ? Color("EHBackgroundDark") : .white)
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 8)
                                            .background(
                                                gameData.flamePathDifficulty == difficulty ? 
                                                Color(difficulty.color) : 
                                                Color("EHCardSurface")
                                            )
                                            .cornerRadius(8)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 8)
                                                    .stroke(Color(difficulty.color).opacity(0.5), lineWidth: 1)
                                            )
                                    }
                                }
                            }
                        }
                        .padding(.bottom, 10)
                        
                        Button(action: startGame) {
                            Text("Start Game")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(Color("EHBackgroundDark"))
                                .frame(width: 200)
                                .padding(.vertical, 16)
                                .background(Color("EHPrimaryOrange"))
                                .cornerRadius(12)
                                .shadow(color: Color("EHPrimaryOrange").opacity(0.4), radius: 10, x: 0, y: 5)
                        }
                    }
                } else if gameState == .paused {
                    VStack(spacing: 20) {
                        Image(systemName: "pause.circle.fill")
                            .font(.system(size: 80))
                            .foregroundColor(Color("EHPrimaryOrange"))
                        
                        Text("Paused")
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundColor(.white)
                        
                        Button(action: togglePause) {
                            Text("Resume")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(Color("EHBackgroundDark"))
                                .frame(width: 200)
                                .padding(.vertical, 16)
                                .background(Color("EHAccentGreen"))
                                .cornerRadius(12)
                        }
                    }
                } else if gameState == .playing && currentRow < rows.count {
                    VStack(spacing: 12) {
                        let rowData = rows[currentRow]
                        HStack(spacing: 12) {
                            ForEach(0..<3) { tileIndex in
                                TileView(
                                    isSafe: tileIndex == rowData.safeTileIndex,
                                    isCompleted: rowData.completed,
                                    onTap: { handleTileTap(tileIndex) }
                                )
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                } else if gameState == .gameOver {
                    GameSummaryView(
                        score: score,
                        accuracy: totalTaps > 0 ? Double(correctTaps) / Double(totalTaps) * 100 : 0,
                        shardsEarned: score / 2,
                        onReplay: resetGame,
                        onExit: { dismiss() }
                    )
                }
                
                Spacer()
                
                if gameState == .ready {
                    Button(action: { dismiss() }) {
                        Text("Back to hub")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                            .padding(.horizontal, 30)
                            .padding(.vertical, 12)
                            .background(Color("EHCardSurface"))
                            .cornerRadius(10)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color("EHSoftGlow").opacity(0.2), lineWidth: 1)
                            )
                    }
                    .padding(.bottom, 30)
                }
            }
        }
        .navigationBarBackButtonHidden(gameState == .playing || gameState == .paused)
        .alert("Quit game?", isPresented: $showQuitConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Quit", role: .destructive) {
                timer?.invalidate()
                timer = nil
                dismiss()
            }
        } message: {
            Text("Your progress will be lost.")
        }
    }
    
    func togglePause() {
        if gameState == .playing {
            timer?.invalidate()
            timer = nil
            gameState = .paused
            isPaused = true
        } else if gameState == .paused {
            gameState = .playing
            isPaused = false
            startTimer()
        }
    }
    
    func startGame() {
        rows = (0..<maxRows).map { _ in
            RowData(safeTileIndex: Int.random(in: 0..<3))
        }
        currentRow = 0
        score = 0
        correctTaps = 0
        totalTaps = 0
        timeRemaining = timePerRow
        gameState = .playing
        gameStartTime = Date()
        startTimer()
    }
    
    func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            timeRemaining -= 0.1
            if timeRemaining <= 0 {
                endGame()
            }
        }
    }
    
    func handleTileTap(_ tileIndex: Int) {
        guard gameState == .playing, currentRow < rows.count else { return }
        
        totalTaps += 1
        let rowData = rows[currentRow]
        
        if tileIndex == rowData.safeTileIndex {
            correctTaps += 1
            score += 10
            rows[currentRow].completed = true
            
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                currentRow += 1
            }
            
            if currentRow >= maxRows {
                endGame()
            } else {
                timeRemaining = timePerRow
            }
        } else {
            endGame()
        }
    }
    
    func endGame() {
        timer?.invalidate()
        timer = nil
        gameState = .gameOver
        
        let accuracy = totalTaps > 0 ? Double(correctTaps) / Double(totalTaps) * 100 : 0
        let shardsEarned = score / 2
        
        if let startTime = gameStartTime {
            let playTime = Int(Date().timeIntervalSince(startTime))
            gameData.addPlayTime(seconds: playTime)
        }
        
        gameData.recordFlamePathGame(score: score, accuracy: accuracy, shardsEarned: shardsEarned)
    }
    
    func resetGame() {
        gameState = .ready
        currentRow = 0
        score = 0
        correctTaps = 0
        totalTaps = 0
        timeRemaining = timePerRow
        rows = []
    }
}

struct TileView: View {
    let isSafe: Bool
    let isCompleted: Bool
    let onTap: () -> Void
    
    @State private var tapped = false
    
    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                tapped = true
            }
            onTap()
        }) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSafe ? Color("EHAccentGreen").opacity(0.3) : Color("EHPrimaryOrange").opacity(0.15))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isSafe ? Color("EHAccentGreen") : Color("EHPrimaryOrange").opacity(0.5), lineWidth: 2)
                    )
                    .shadow(color: isSafe ? Color("EHAccentGreen").opacity(0.4) : .clear, radius: isSafe ? 8 : 0, x: 0, y: 0)
                
                if isSafe {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 40))
                        .foregroundColor(Color("EHAccentGreen"))
                } else {
                    Image(systemName: "xmark")
                        .font(.system(size: 30))
                        .foregroundColor(Color("EHPrimaryOrange").opacity(0.6))
                }
            }
            .frame(height: 120)
            .scaleEffect(tapped && isSafe ? 0.95 : 1.0)
            .opacity(isCompleted ? 0.5 : 1.0)
        }
        .disabled(isCompleted)
    }
}

struct GameSummaryView: View {
    let score: Int
    let accuracy: Double
    let shardsEarned: Int
    let onReplay: () -> Void
    let onExit: () -> Void
    
    @State private var showContent = false
    
    var body: some View {
        VStack(spacing: 24) {
            VStack(spacing: 12) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(Color("EHAccentGreen"))
                
                Text("Trial Complete")
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundColor(.white)
            }
            .opacity(showContent ? 1 : 0)
            .offset(y: showContent ? 0 : 20)
            
            VStack(spacing: 16) {
                SummaryRow(label: "Rows cleared", value: "\(score / 10)")
                SummaryRow(label: "Accuracy", value: String(format: "%.0f%%", accuracy))
                SummaryRow(label: "Ember shards gained", value: "+\(shardsEarned)", highlight: true)
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color("EHCardSurface"))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color("EHSoftGlow").opacity(0.2), lineWidth: 1)
                    )
            )
            .padding(.horizontal, 30)
            .opacity(showContent ? 1 : 0)
            .offset(y: showContent ? 0 : 20)
            
            VStack(spacing: 12) {
                    Button(action: onReplay) {
                        Text("Play again")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(Color("EHBackgroundDark"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color("EHPrimaryOrange"))
                        .cornerRadius(12)
                }
                
                Button(action: onExit) {
                    Text("Back to hub")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color("EHCardSurface"))
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color("EHSoftGlow").opacity(0.2), lineWidth: 1)
                        )
                }
            }
            .padding(.horizontal, 30)
            .opacity(showContent ? 1 : 0)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6).delay(0.2)) {
                showContent = true
            }
        }
    }
}

struct SummaryRow: View {
    let label: String
    let value: String
    var highlight: Bool = false
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(.white.opacity(0.8))
            Spacer()
            Text(value)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(highlight ? Color("EHPrimaryOrange") : .white)
        }
    }
}

