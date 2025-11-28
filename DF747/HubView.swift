//
//  HubView.swift
//  DF747
//

import SwiftUI

struct HubView: View {
    @EnvironmentObject var gameData: GameDataManager
    @State private var pulseAnimation = false
    @State private var showFlamePathGame = false
    @State private var showRuneOrderGame = false
    @State private var showCrystalSyncGame = false
    @State private var showHoardOverview = false
    @State private var showSettings = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 25) {
                    // Top Section - Current Progress
                    VStack(spacing: 12) {
                        Text("Today's route")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color("EHSoftGlow").opacity(0.8))
                        
                        HStack(spacing: 12) {
                            Image(systemName: "flame.fill")
                                .foregroundColor(Color("EHPrimaryOrange"))
                                .font(.system(size: 20))
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Ember Level \(gameData.emberHoardLevel)")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.white)
                                
                                GeometryReader { geometry in
                                    ZStack(alignment: .leading) {
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(Color("EHCardSurface"))
                                            .frame(height: 8)
                                        
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(Color("EHAccentGreen"))
                                            .frame(width: geometry.size.width * gameData.progressToNextLevel, height: 8)
                                    }
                                }
                                .frame(height: 8)
                            }
                            
                            Spacer()
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color("EHCardSurface"))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color("EHSoftGlow").opacity(0.2), lineWidth: 1)
                                )
                        )
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    
                    // Mini-Games Section
                    VStack(spacing: 16) {
                        GameCard(
                            title: "Flame Path Sprint",
                            description: "Test your reaction speed on the ember path",
                            bestScoreLabel: "Best: \(gameData.flamePathBestScore) rows",
                            lastScoreLabel: gameData.flamePathGamesPlayed > 0 ? "Last: \(gameData.flamePathLastScore) rows" : "Not played yet",
                            iconName: "flame.fill",
                            pulseAnimation: pulseAnimation && shouldPulse(game: 0),
                            action: { showFlamePathGame = true }
                        )
                        
                        GameCard(
                            title: "Rune Order Rush",
                            description: "Order glowing runes by value as fast as you can",
                            bestScoreLabel: gameData.runeOrderBestTime < Double.greatestFiniteMagnitude ? String(format: "Best: %.1fs", gameData.runeOrderBestTime) : "Best: --",
                            lastScoreLabel: gameData.runeOrderGamesPlayed > 0 ? String(format: "Last: %.1fs", gameData.runeOrderLastTime) : "Not played yet",
                            iconName: "sparkles",
                            pulseAnimation: pulseAnimation && shouldPulse(game: 1),
                            action: { showRuneOrderGame = true }
                        )
                        
                        GameCard(
                            title: "Crystal Sync Pulse",
                            description: "Perfect your timing with the pulsing crystal",
                            bestScoreLabel: String(format: "Best: %.0f%% precision", gameData.crystalSyncBestPrecision),
                            lastScoreLabel: gameData.crystalSyncGamesPlayed > 0 ? String(format: "Last: %.0f%% precision", gameData.crystalSyncLastPrecision) : "Not played yet",
                            iconName: "circle.hexagongrid.fill",
                            pulseAnimation: pulseAnimation && shouldPulse(game: 2),
                            action: { showCrystalSyncGame = true }
                        )
                    }
                    .padding(.horizontal, 20)
                    
                    // Bottom Actions Section
                    VStack(spacing: 12) {
                        Button(action: { showHoardOverview = true }) {
                            HStack {
                                Image(systemName: "sparkles.rectangle.stack.fill")
                                    .font(.system(size: 18))
                                Text("View hoard overview")
                                    .font(.system(size: 17, weight: .medium))
                            }
                            .foregroundColor(Color("EHBackgroundDark"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color("EHAccentGreen"))
                            .cornerRadius(12)
                        }
                        
                        Button(action: { showSettings = true }) {
                            HStack {
                                Image(systemName: "gearshape.fill")
                                    .font(.system(size: 18))
                                Text("Settings & statistics")
                                    .font(.system(size: 17, weight: .medium))
                            }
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
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                }
            }
            .background(Color("EHBackgroundDark").ignoresSafeArea())
            .navigationDestination(isPresented: $showFlamePathGame) {
                FlamePathGameView()
            }
            .navigationDestination(isPresented: $showRuneOrderGame) {
                RuneOrderGameView()
            }
            .navigationDestination(isPresented: $showCrystalSyncGame) {
                CrystalSyncGameView()
            }
            .navigationDestination(isPresented: $showHoardOverview) {
                HoardOverviewView()
            }
            .navigationDestination(isPresented: $showSettings) {
                SettingsView()
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                pulseAnimation = true
            }
        }
    }
    
    private func shouldPulse(game: Int) -> Bool {
        let plays = [gameData.flamePathGamesPlayed, gameData.runeOrderGamesPlayed, gameData.crystalSyncGamesPlayed]
        guard !plays.allSatisfy({ $0 == 0 }) else { return game == 0 }
        
        if let minPlays = plays.min(), minPlays < plays.max() ?? 0 {
            return plays[game] == minPlays
        }
        return false
    }
}

struct GameCard: View {
    let title: String
    let description: String
    let bestScoreLabel: String
    let lastScoreLabel: String
    let iconName: String
    let pulseAnimation: Bool
    let action: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Image(systemName: iconName)
                    .font(.system(size: 24))
                    .foregroundColor(Color("EHPrimaryOrange"))
                    .frame(width: 40, height: 40)
                    .background(
                        Circle()
                            .fill(Color("EHPrimaryOrange").opacity(0.15))
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text(description)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.white.opacity(0.7))
                        .lineLimit(2)
                        .minimumScaleFactor(0.9)
                }
                
                Spacer()
            }
            
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(bestScoreLabel)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Color("EHAccentGreen"))
                    Text(lastScoreLabel)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(.white.opacity(0.6))
                }
                
                Spacer()
            }
            
                        Button(action: action) {
                Text("Play")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color("EHBackgroundDark"))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color("EHPrimaryOrange"))
                    .cornerRadius(10)
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color("EHCardSurface"))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(
                            pulseAnimation ? Color("EHSoftGlow").opacity(0.5) : Color("EHSoftGlow").opacity(0.2),
                            lineWidth: pulseAnimation ? 2 : 1
                        )
                )
                .shadow(color: Color("EHPrimaryOrange").opacity(pulseAnimation ? 0.2 : 0.1), radius: pulseAnimation ? 12 : 8, x: 0, y: 4)
        )
        .scaleEffect(pulseAnimation ? 1.02 : 1.0)
    }
}

