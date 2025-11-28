//
//  RuneOrderGameView.swift
//  DF747
//

import SwiftUI

struct RuneOrderGameView: View {
    @EnvironmentObject var gameData: GameDataManager
    @Environment(\.dismiss) var dismiss
    
    @State private var gameState: GameState = .ready
    @State private var runes: [RuneData] = []
    @State private var tappedRunes: [UUID] = []
    @State private var mistakes = 0
    @State private var startTime: Date?
    @State private var elapsedTime: Double = 0
    @State private var timer: Timer?
    @State private var gameStartTime: Date?
    @State private var wrongRuneId: UUID?
    @State private var isPaused = false
    @State private var showQuitConfirmation = false
    @State private var pausedTime: Double = 0
    
    enum GameState {
        case ready, playing, paused, gameOver
    }
    
    struct RuneData: Identifiable {
        let id = UUID()
        let value: Int
        let symbol: String
        var position: CGPoint = .zero
    }
    
    var runeCount: Int {
        switch gameData.runeOrderDifficulty {
        case .easy: return 5
        case .normal: return 7
        case .hard: return 9
        }
    }
    
    var body: some View {
        ZStack {
            Color("EHBackgroundDark")
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                // Header
                VStack(spacing: 8) {
                    Text("Rune Order Rush")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(.white)
                    
                    if gameState == .ready {
                        Text("Tap the runes from lowest to highest value as fast as you can")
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
                    
                    HStack(spacing: 30) {
                        VStack(spacing: 4) {
                            Text(String(format: "%.1fs", elapsedTime))
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(Color("EHPrimaryOrange"))
                            Text("Time")
                                .font(.system(size: 13, weight: .regular))
                                .foregroundColor(.white.opacity(0.7))
                        }
                        
                        VStack(spacing: 4) {
                            Text("\(tappedRunes.count)/\(runeCount)")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(Color("EHAccentGreen"))
                            Text("Progress")
                                .font(.system(size: 13, weight: .regular))
                                .foregroundColor(.white.opacity(0.7))
                        }
                        
                        VStack(spacing: 4) {
                            Text("\(mistakes)")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(mistakes > 0 ? Color.red.opacity(0.8) : .white)
                            Text("Mistakes")
                                .font(.system(size: 13, weight: .regular))
                                .foregroundColor(.white.opacity(0.7))
                        }
                    }
                    .padding(.vertical, 16)
                    .padding(.horizontal, 20)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color("EHCardSurface"))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color("EHSoftGlow").opacity(0.2), lineWidth: 1)
                            )
                    )
                    .padding(.horizontal, 20)
                }
                
                Spacer()
                
                // Game Area
                if gameState == .ready {
                    VStack(spacing: 20) {
                        Image(systemName: "sparkles")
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
                                        gameData.runeOrderDifficulty = difficulty
                                    }) {
                                        VStack(spacing: 4) {
                                            Text(difficulty.displayName)
                                                .font(.system(size: 14, weight: .medium))
                                            Text(difficulty == .easy ? "5 runes" : difficulty == .normal ? "7 runes" : "9 runes")
                                                .font(.system(size: 11, weight: .regular))
                                        }
                                        .foregroundColor(gameData.runeOrderDifficulty == difficulty ? Color("EHBackgroundDark") : .white)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(
                                            gameData.runeOrderDifficulty == difficulty ? 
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
                        
                        Text(String(format: "Time: %.1fs", pausedTime))
                            .font(.system(size: 18, weight: .regular))
                            .foregroundColor(.white.opacity(0.7))
                        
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
                } else if gameState == .playing {
                    GeometryReader { geometry in
                        ZStack {
                            ForEach(runes) { rune in
                                RuneView(
                                    rune: rune,
                                    isTapped: tappedRunes.contains(rune.id),
                                    isWrong: wrongRuneId == rune.id,
                                    onTap: { handleRuneTap(rune) }
                                )
                                .position(rune.position)
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .onAppear {
                            layoutRunes(in: geometry.size)
                        }
                    }
                    .padding(.horizontal, 20)
                } else if gameState == .gameOver {
                    RuneGameSummaryView(
                        time: elapsedTime,
                        mistakes: mistakes,
                        crystalsEarned: calculateCrystals(),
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
            pausedTime = elapsedTime
            gameState = .paused
            isPaused = true
        } else if gameState == .paused {
            gameState = .playing
            isPaused = false
            startTime = Date().addingTimeInterval(-pausedTime)
            timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
                if let start = startTime {
                    elapsedTime = Date().timeIntervalSince(start)
                }
            }
        }
    }
    
    func startGame() {
        let values = Array(1...runeCount).shuffled()
        runes = values.map { value in
            RuneData(value: value, symbol: "\(value)")
        }
        tappedRunes = []
        mistakes = 0
        elapsedTime = 0
        wrongRuneId = nil
        gameState = .playing
        startTime = Date()
        gameStartTime = Date()
        
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            if let start = startTime {
                elapsedTime = Date().timeIntervalSince(start)
            }
        }
    }
    
    func layoutRunes(in size: CGSize) {
        let padding: CGFloat = 60
        
        var positions: [CGPoint] = []
        let minDistance: CGFloat = 80
        
        for _ in 0..<runeCount {
            var attempts = 0
            var newPosition: CGPoint
            
            repeat {
                newPosition = CGPoint(
                    x: CGFloat.random(in: padding...(size.width - padding)),
                    y: CGFloat.random(in: padding...(size.height - padding))
                )
                attempts += 1
            } while positions.contains(where: { distance($0, newPosition) < minDistance }) && attempts < 100
            
            positions.append(newPosition)
        }
        
        for (index, position) in positions.enumerated() {
            runes[index].position = position
        }
    }
    
    func distance(_ p1: CGPoint, _ p2: CGPoint) -> CGFloat {
        sqrt(pow(p2.x - p1.x, 2) + pow(p2.y - p1.y, 2))
    }
    
    func handleRuneTap(_ rune: RuneData) {
        guard gameState == .playing, !isPaused else { return }
        
        let expectedValue = tappedRunes.count + 1
        
        if rune.value == expectedValue {
            tappedRunes.append(rune.id)
            wrongRuneId = nil
            
            if tappedRunes.count == runeCount {
                endGame()
            }
        } else {
            mistakes += 1
            wrongRuneId = rune.id
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                wrongRuneId = nil
            }
        }
    }
    
    func calculateCrystals() -> Int {
        let baseReward = 10
        let timeBonus = max(0, Int((20.0 - elapsedTime) / 2.0))
        let mistakePenalty = mistakes * 2
        return max(1, baseReward + timeBonus - mistakePenalty)
    }
    
    func endGame() {
        timer?.invalidate()
        timer = nil
        gameState = .gameOver
        
        let crystals = calculateCrystals()
        let score = Int((20.0 - elapsedTime) * 10)
        
        if let startTime = gameStartTime {
            let playTime = Int(Date().timeIntervalSince(startTime))
            gameData.addPlayTime(seconds: playTime)
        }
        
        gameData.recordRuneOrderGame(time: elapsedTime, mistakes: mistakes, crystalsEarned: crystals, score: max(0, score))
    }
    
    func resetGame() {
        gameState = .ready
        runes = []
        tappedRunes = []
        mistakes = 0
        elapsedTime = 0
        wrongRuneId = nil
    }
}

struct RuneView: View {
    let rune: RuneOrderGameView.RuneData
    let isTapped: Bool
    let isWrong: Bool
    let onTap: () -> Void
    
    @State private var scale: CGFloat = 1.0
    @State private var shake: CGFloat = 0
    
    var body: some View {
        Button(action: {
            if !isTapped {
                onTap()
            }
        }) {
            ZStack {
                Circle()
                    .fill(
                        isTapped ? Color("EHAccentGreen").opacity(0.3) :
                        isWrong ? Color.red.opacity(0.3) :
                        Color("EHCardSurface")
                    )
                    .overlay(
                        Circle()
                            .stroke(
                                isTapped ? Color("EHAccentGreen") :
                                isWrong ? Color.red :
                                Color("EHPrimaryOrange"),
                                lineWidth: 3
                            )
                    )
                    .frame(width: 70, height: 70)
                    .shadow(
                        color: isTapped ? Color("EHAccentGreen").opacity(0.4) :
                               isWrong ? Color.red.opacity(0.4) :
                               Color("EHPrimaryOrange").opacity(0.3),
                        radius: 8,
                        x: 0,
                        y: 0
                    )
                
                if isTapped {
                    Image(systemName: "checkmark")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color("EHAccentGreen"))
                } else {
                    Text(rune.symbol)
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(isWrong ? Color.red : .white)
                }
            }
            .scaleEffect(isTapped ? 0.9 : scale)
            .offset(x: shake)
        }
        .disabled(isTapped)
        .onChange(of: isTapped) { newValue in
            if newValue {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    scale = 0.9
                }
            }
        }
        .onChange(of: isWrong) { newValue in
            if newValue {
                withAnimation(.linear(duration: 0.1).repeatCount(3, autoreverses: true)) {
                    shake = 5
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    shake = 0
                }
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) {
                scale = 1.0
            }
        }
    }
}

struct RuneGameSummaryView: View {
    let time: Double
    let mistakes: Int
    let crystalsEarned: Int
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
                SummaryRow(label: "Time taken", value: String(format: "%.1fs", time))
                SummaryRow(label: "Mistakes", value: "\(mistakes)")
                SummaryRow(label: "Crystals earned", value: "+\(crystalsEarned)", highlight: true)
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

