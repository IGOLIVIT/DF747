//
//  CrystalSyncGameView.swift
//  DF747
//

import SwiftUI

struct PulsingRingView: View {
    let duration: Double
    @Binding var pulseScale: CGFloat
    let startDate = Date()
    
    init(duration: Double = 1.5, pulseScale: Binding<CGFloat>) {
        self.duration = duration
        self._pulseScale = pulseScale
    }
    
    var body: some View {
        TimelineView(.animation) { timeline in
            let elapsed = timeline.date.timeIntervalSince(startDate)
            let cycle = elapsed.truncatingRemainder(dividingBy: duration * 2)
            let progress = cycle / duration
            let scale: CGFloat = progress <= 1.0 ? 
                0.6 + (progress * 0.6) : 
                1.2 - ((progress - 1.0) * 0.6)
            
            ZStack {
                // Target ring (static)
                Circle()
                    .stroke(Color("EHAccentGreen"), lineWidth: 20)
                    .frame(width: 250, height: 250)
                    .shadow(color: Color("EHAccentGreen").opacity(0.5), radius: 15, x: 0, y: 0)
                
                // Pulsing inner ring
                Circle()
                    .stroke(Color("EHPrimaryOrange"), lineWidth: 16)
                    .frame(width: 250 * scale, height: 250 * scale)
                    .shadow(color: Color("EHPrimaryOrange").opacity(0.6), radius: 10, x: 0, y: 0)
                
                // Center indicator
                Circle()
                    .fill(Color("EHSoftGlow").opacity(0.3))
                    .frame(width: 60, height: 60)
                
                Image(systemName: "hand.tap.fill")
                    .font(.system(size: 30))
                    .foregroundColor(Color("EHSoftGlow"))
            }
            .onChange(of: scale) { newValue in
                DispatchQueue.main.async {
                    pulseScale = newValue
                }
            }
        }
    }
}

struct CrystalSyncGameView: View {
    @EnvironmentObject var gameData: GameDataManager
    @Environment(\.dismiss) var dismiss
    
    @State private var gameState: GameState = .ready
    @State private var attempts = 0
    
    var totalAttempts: Int {
        switch gameData.crystalSyncDifficulty {
        case .easy: return 7
        case .normal: return 5
        case .hard: return 3
        }
    }
    
    var pulseDuration: Double {
        switch gameData.crystalSyncDifficulty {
        case .easy: return 2.0
        case .normal: return 1.5
        case .hard: return 1.0
        }
    }
    @State private var currentScore = 0
    @State private var tapResults: [TapResult] = []
    @State private var pulseScale: CGFloat = 0.6
    @State private var gameStartTime: Date?
    @State private var feedbackText = ""
    @State private var feedbackColor: Color = .white
    @State private var showFeedback = false
    @State private var isPaused = false
    @State private var showQuitConfirmation = false
    @State private var animationID = UUID()
    @State private var animationTimer: Timer?
    @State private var animationStartTime: Date?
    
    enum GameState {
        case ready, playing, paused, gameOver
    }
    
    struct TapResult {
        let precision: Double
        let sigils: Int
        let rating: String
    }
    
    let targetRange: ClosedRange<CGFloat> = 0.85...0.95
    
    var body: some View {
        ZStack {
            Color("EHBackgroundDark")
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                // Header
                VStack(spacing: 8) {
                    Text("Crystal Sync Pulse")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(.white)
                    
                    if gameState == .ready {
                        Text("Tap when the inner ring aligns with the glowing band")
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
                            Text("\(attempts)/\(totalAttempts)")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(Color("EHAccentGreen"))
                            Text("Attempts")
                                .font(.system(size: 13, weight: .regular))
                                .foregroundColor(.white.opacity(0.7))
                        }
                        
                        VStack(spacing: 4) {
                            Text("\(currentScore)")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(Color("EHPrimaryOrange"))
                            Text("Sigils")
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
                        Image(systemName: "circle.hexagongrid.fill")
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
                                        gameData.crystalSyncDifficulty = difficulty
                                    }) {
                                        VStack(spacing: 4) {
                                            Text(difficulty.displayName)
                                                .font(.system(size: 14, weight: .medium))
                                            Text(difficulty == .easy ? "7 taps" : difficulty == .normal ? "5 taps" : "3 taps")
                                                .font(.system(size: 11, weight: .regular))
                                        }
                                        .foregroundColor(gameData.crystalSyncDifficulty == difficulty ? Color("EHBackgroundDark") : .white)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(
                                            gameData.crystalSyncDifficulty == difficulty ? 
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
                        
                        Text("Attempt \(attempts)/\(totalAttempts)")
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
                    VStack(spacing: 30) {
                        PulsingRingView(duration: pulseDuration, pulseScale: $pulseScale)
                            .id(animationID)
                        
                        Button(action: handleTap) {
                            Text("TAP NOW")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(Color("EHBackgroundDark"))
                                .frame(width: 180)
                                .padding(.vertical, 18)
                                .background(Color("EHPrimaryOrange"))
                                .cornerRadius(12)
                                .shadow(color: Color("EHPrimaryOrange").opacity(0.4), radius: 10, x: 0, y: 5)
                        }
                        
                        if showFeedback {
                            Text(feedbackText)
                                .font(.system(size: 22, weight: .semibold))
                                .foregroundColor(feedbackColor)
                                .transition(.opacity.combined(with: .scale))
                        }
                    }
                } else if gameState == .gameOver {
                    CrystalGameSummaryView(
                        totalSigils: currentScore,
                        precision: calculatePrecision(),
                        tapResults: tapResults,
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
                dismiss()
            }
        } message: {
            Text("Your progress will be lost.")
        }
    }
    
    func togglePause() {
        if gameState == .playing {
            gameState = .paused
            isPaused = true
        } else if gameState == .paused {
            gameState = .playing
            isPaused = false
            startPulseAnimation()
        }
    }
    
    func startGame() {
        attempts = 0
        currentScore = 0
        tapResults = []
        gameState = .playing
        gameStartTime = Date()
        showFeedback = false
        startPulseAnimation()
    }
    
    func startPulseAnimation() {
        animationID = UUID()
    }
    
    func handleTap() {
        guard gameState == .playing, !isPaused else { return }
        
        attempts += 1
        
        let precision = abs(pulseScale - 0.9) / 0.5
        let normalizedPrecision = max(0, min(1, 1 - precision))
        
        var sigils = 0
        var rating = ""
        var color: Color = .white
        
        if targetRange.contains(pulseScale) {
            sigils = 10
            rating = "Perfect!"
            color = Color("EHAccentGreen")
        } else if (0.75...0.85).contains(pulseScale) || (0.95...1.05).contains(pulseScale) {
            sigils = 5
            rating = "Good"
            color = Color("EHPrimaryOrange")
        } else {
            sigils = 1
            rating = "Miss"
            color = .white.opacity(0.6)
        }
        
        currentScore += sigils
        tapResults.append(TapResult(precision: normalizedPrecision * 100, sigils: sigils, rating: rating))
        
        feedbackText = "+\(sigils) · \(rating)"
        feedbackColor = color
        
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            showFeedback = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            withAnimation {
                showFeedback = false
            }
            
            if attempts >= totalAttempts {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    endGame()
                }
            }
        }
    }
    
    func calculatePrecision() -> Double {
        guard !tapResults.isEmpty else { return 0 }
        let totalPrecision = tapResults.reduce(0.0) { $0 + $1.precision }
        return totalPrecision / Double(tapResults.count)
    }
    
    func endGame() {
        gameState = .gameOver
        
        let precision = calculatePrecision()
        
        if let startTime = gameStartTime {
            let playTime = Int(Date().timeIntervalSince(startTime))
            gameData.addPlayTime(seconds: playTime)
        }
        
        gameData.recordCrystalSyncGame(precision: precision, sigilsEarned: currentScore, score: currentScore)
    }
    
    func resetGame() {
        gameState = .ready
        attempts = 0
        currentScore = 0
        tapResults = []
        pulseScale = 0.6
        showFeedback = false
    }
}

struct CrystalGameSummaryView: View {
    let totalSigils: Int
    let precision: Double
    let tapResults: [CrystalSyncGameView.TapResult]
    let onReplay: () -> Void
    let onExit: () -> Void
    
    @State private var showContent = false
    
    var body: some View {
        ScrollView {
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
                    SummaryRow(label: "Precision score", value: String(format: "%.0f%%", precision))
                    SummaryRow(label: "Ancient sigils earned", value: "+\(totalSigils)", highlight: true)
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
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("Tap Results")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white.opacity(0.8))
                        .padding(.horizontal, 30)
                    
                    VStack(spacing: 8) {
                        ForEach(Array(tapResults.enumerated()), id: \.offset) { index, result in
                            HStack {
                                Text("Tap \(index + 1)")
                                    .font(.system(size: 15, weight: .regular))
                                    .foregroundColor(.white.opacity(0.7))
                                Spacer()
                                Text(result.rating)
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundColor(ratingColor(result.rating))
                                Text("+\(result.sigils)")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(Color("EHPrimaryOrange"))
                                    .frame(width: 40, alignment: .trailing)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Color("EHCardSurface").opacity(0.5))
                            .cornerRadius(8)
                        }
                    }
                    .padding(.horizontal, 30)
                }
                .opacity(showContent ? 1 : 0)
                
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
                .padding(.bottom, 30)
                .opacity(showContent ? 1 : 0)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6).delay(0.2)) {
                showContent = true
            }
        }
    }
    
    func ratingColor(_ rating: String) -> Color {
        switch rating {
        case "Perfect!":
            return Color("EHAccentGreen")
        case "Good":
            return Color("EHPrimaryOrange")
        default:
            return .white.opacity(0.6)
        }
    }
}

