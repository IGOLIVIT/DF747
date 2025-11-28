//
//  SettingsView.swift
//  DF747
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var gameData: GameDataManager
    @Environment(\.dismiss) var dismiss
    @State private var showResetAlert = false
    @State private var showOnboarding = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 25) {
                // Header
                VStack(spacing: 8) {
                    Text("Settings & Statistics")
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text("Track your progress and manage your trials")
                        .font(.system(size: 15, weight: .regular))
                        .foregroundColor(.white.opacity(0.7))
                }
                .padding(.top, 20)
                
                // Overall Statistics
                VStack(alignment: .leading, spacing: 12) {
                    Text("Overall Statistics")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                    
                    VStack(spacing: 12) {
                        StatRow(label: "Total play sessions", value: "\(gameData.totalPlaySessions)")
                        StatRow(label: "Total time spent", value: formatTime(gameData.totalTimeSpentSeconds))
                        StatRow(label: "Total games played", value: "\(gameData.totalGamesPlayed)")
                        StatRow(label: "Highest Ember Level", value: "\(gameData.highestHoardLevel)")
                        
                        if !gameData.lastSessionDate.isEmpty {
                            StatRow(label: "Last session", value: gameData.lastSessionDate)
                        }
                    }
                    .padding(16)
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
                
                // Resources Summary
                VStack(alignment: .leading, spacing: 12) {
                    Text("Total Resources Collected")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                    
                    VStack(spacing: 12) {
                        StatRow(
                            label: "Ember Shards",
                            value: "\(gameData.totalEmberShards)",
                            iconName: "flame.fill",
                            iconColor: Color("EHPrimaryOrange")
                        )
                        StatRow(
                            label: "Dragon Crystals",
                            value: "\(gameData.totalDragonCrystals)",
                            iconName: "diamond.fill",
                            iconColor: Color("EHAccentGreen")
                        )
                        StatRow(
                            label: "Ancient Sigils",
                            value: "\(gameData.totalAncientSigils)",
                            iconName: "seal.fill",
                            iconColor: Color("EHSoftGlow")
                        )
                    }
                    .padding(16)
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
                
                // Game-Specific Stats
                VStack(alignment: .leading, spacing: 12) {
                    Text("Game Statistics")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                    
                    // Flame Path Sprint
                    GameStatCard(
                        gameName: "Flame Path Sprint",
                        iconName: "flame.fill",
                        stats: [
                            ("Games played", "\(gameData.flamePathGamesPlayed)"),
                            ("Best score", "\(gameData.flamePathBestScore) rows"),
                            ("Best accuracy", String(format: "%.0f%%", gameData.flamePathBestAccuracy))
                        ]
                    )
                    
                    // Rune Order Rush
                    GameStatCard(
                        gameName: "Rune Order Rush",
                        iconName: "sparkles",
                        stats: [
                            ("Games played", "\(gameData.runeOrderGamesPlayed)"),
                            ("Best time", gameData.runeOrderBestTime < Double.greatestFiniteMagnitude ? String(format: "%.1fs", gameData.runeOrderBestTime) : "N/A"),
                            ("Least mistakes", gameData.runeOrderLeastMistakes < Int.max ? "\(gameData.runeOrderLeastMistakes)" : "N/A")
                        ]
                    )
                    
                    // Crystal Sync Pulse
                    GameStatCard(
                        gameName: "Crystal Sync Pulse",
                        iconName: "circle.hexagongrid.fill",
                        stats: [
                            ("Games played", "\(gameData.crystalSyncGamesPlayed)"),
                            ("Best precision", String(format: "%.0f%%", gameData.crystalSyncBestPrecision)),
                            ("Total trials", "\(gameData.crystalSyncGamesPlayed * 5)")
                        ]
                    )
                }
                .padding(.horizontal, 20)
                
                // Actions
                VStack(spacing: 12) {
                    Button(action: { showOnboarding = true }) {
                        HStack {
                            Image(systemName: "book.fill")
                                .font(.system(size: 16))
                            Text("View onboarding again")
                                .font(.system(size: 16, weight: .medium))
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
                    
                    Button(action: { showResetAlert = true }) {
                        HStack {
                            Image(systemName: "arrow.counterclockwise")
                                .font(.system(size: 16))
                            Text("Reset progress")
                                .font(.system(size: 16, weight: .medium))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color.red.opacity(0.2))
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.red.opacity(0.4), lineWidth: 1)
                        )
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
        }
        .background(Color("EHBackgroundDark").ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .alert("Reset all progress?", isPresented: $showResetAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Reset", role: .destructive) {
                gameData.resetAllProgress()
                dismiss()
            }
        } message: {
            Text("This will erase your hoard, scores and statistics. This cannot be undone.")
        }
        .fullScreenCover(isPresented: $showOnboarding) {
            OnboardingView(isPresented: $showOnboarding)
                .environmentObject(gameData)
        }
    }
    
    func formatTime(_ seconds: Int) -> String {
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        let secs = seconds % 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else if minutes > 0 {
            return "\(minutes)m \(secs)s"
        } else {
            return "\(secs)s"
        }
    }
}

struct StatRow: View {
    let label: String
    let value: String
    var iconName: String? = nil
    var iconColor: Color? = nil
    
    var body: some View {
        HStack(spacing: 12) {
            if let icon = iconName, let color = iconColor {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(color)
                    .frame(width: 24)
            }
            
            Text(label)
                .font(.system(size: 15, weight: .regular))
                .foregroundColor(.white.opacity(0.8))
            
            Spacer()
            
            Text(value)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
        }
    }
}

struct GameStatCard: View {
    let gameName: String
    let iconName: String
    let stats: [(String, String)]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: iconName)
                    .font(.system(size: 20))
                    .foregroundColor(Color("EHPrimaryOrange"))
                    .frame(width: 32, height: 32)
                    .background(
                        Circle()
                            .fill(Color("EHPrimaryOrange").opacity(0.15))
                    )
                
                Text(gameName)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
            }
            
            Divider()
                .background(.white.opacity(0.2))
            
            VStack(spacing: 8) {
                ForEach(stats, id: \.0) { stat in
                    HStack {
                        Text(stat.0)
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(.white.opacity(0.7))
                        Spacer()
                        Text(stat.1)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color("EHAccentGreen"))
                    }
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color("EHCardSurface"))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color("EHSoftGlow").opacity(0.2), lineWidth: 1)
                )
        )
    }
}

