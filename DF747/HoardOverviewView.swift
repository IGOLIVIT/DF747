//
//  HoardOverviewView.swift
//  DF747
//

import SwiftUI

struct HoardOverviewView: View {
    @EnvironmentObject var gameData: GameDataManager
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ScrollView {
            VStack(spacing: 25) {
                // Header
                VStack(spacing: 8) {
                    Text("Hoard Overview")
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text("Your collection of mystical treasures")
                        .font(.system(size: 15, weight: .regular))
                        .foregroundColor(.white.opacity(0.7))
                }
                .padding(.top, 20)
                
                // Current Level
                VStack(spacing: 16) {
                    HStack {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 40))
                            .foregroundColor(Color("EHPrimaryOrange"))
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Ember Level \(gameData.emberHoardLevel)")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text(gameData.currentTier().name)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(Color("EHAccentGreen"))
                        }
                        
                        Spacer()
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Progress to Level \(gameData.emberHoardLevel + 1)")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.white.opacity(0.8))
                            Spacer()
                            Text("\(Int(gameData.progressToNextLevel * 100))%")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color("EHAccentGreen"))
                        }
                        
                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(Color("EHCardSurface"))
                                    .frame(height: 12)
                                
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(
                                        LinearGradient(
                                            gradient: Gradient(colors: [Color("EHAccentGreen"), Color("EHPrimaryOrange")]),
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .frame(width: geometry.size.width * gameData.progressToNextLevel, height: 12)
                            }
                        }
                        .frame(height: 12)
                    }
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color("EHCardSurface"))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color("EHSoftGlow").opacity(0.3), lineWidth: 2)
                        )
                        .shadow(color: Color("EHPrimaryOrange").opacity(0.2), radius: 15, x: 0, y: 5)
                )
                .padding(.horizontal, 20)
                
                // Resources
                VStack(alignment: .leading, spacing: 12) {
                    Text("Collected Resources")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                    
                    VStack(spacing: 12) {
                        ResourceCard(
                            iconName: "flame.fill",
                            resourceName: "Ember Shards",
                            amount: gameData.totalEmberShards,
                            color: Color("EHPrimaryOrange")
                        )
                        
                        ResourceCard(
                            iconName: "diamond.fill",
                            resourceName: "Dragon Crystals",
                            amount: gameData.totalDragonCrystals,
                            color: Color("EHAccentGreen")
                        )
                        
                        ResourceCard(
                            iconName: "seal.fill",
                            resourceName: "Ancient Sigils",
                            amount: gameData.totalAncientSigils,
                            color: Color("EHSoftGlow")
                        )
                    }
                    .padding(.horizontal, 20)
                }
                
                // Relic Tiers
                VStack(alignment: .leading, spacing: 12) {
                    Text("Relic Tiers")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                    
                    Text("Unlock higher tiers by growing your ember hoard. Each tier represents your mastery of the trials.")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.white.opacity(0.7))
                        .lineSpacing(4)
                        .padding(.horizontal, 20)
                    
                    VStack(spacing: 12) {
                        ForEach(gameData.relicTiers, id: \.name) { tier in
                            RelicTierCard(
                                tier: tier,
                                isUnlocked: gameData.emberHoardLevel >= tier.requiredLevel,
                                isCurrent: gameData.currentTier().name == tier.name
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.bottom, 30)
            }
        }
        .background(Color("EHBackgroundDark").ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ResourceCard: View {
    let iconName: String
    let resourceName: String
    let amount: Int
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.2))
                    .frame(width: 50, height: 50)
                
                Image(systemName: iconName)
                    .font(.system(size: 24))
                    .foregroundColor(color)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(resourceName)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white.opacity(0.9))
                
                Text("\(amount)")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(color)
            }
            
            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color("EHCardSurface"))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(color.opacity(0.3), lineWidth: 1)
                )
        )
    }
}

struct RelicTierCard: View {
    let tier: GameDataManager.RelicTier
    let isUnlocked: Bool
    let isCurrent: Bool
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(isUnlocked ? Color("EHAccentGreen").opacity(0.2) : Color("EHCardSurface"))
                    .frame(width: 50, height: 50)
                    .overlay(
                        Circle()
                            .stroke(isUnlocked ? Color("EHAccentGreen") : .white.opacity(0.2), lineWidth: 2)
                    )
                
                if isUnlocked {
                    Image(systemName: "checkmark")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color("EHAccentGreen"))
                } else {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white.opacity(0.3))
                }
            }
            
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(tier.name)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(isUnlocked ? .white : .white.opacity(0.5))
                    
                    if isCurrent {
                        Text("CURRENT")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(Color("EHBackgroundDark"))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color("EHPrimaryOrange"))
                            .cornerRadius(4)
                    }
                }
                
                Text(tier.description)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundColor(.white.opacity(0.6))
                    .lineLimit(2)
                
                Text("Requires Level \(tier.requiredLevel)")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(isUnlocked ? Color("EHAccentGreen") : Color("EHPrimaryOrange").opacity(0.7))
            }
            
            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color("EHCardSurface"))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(
                            isCurrent ? Color("EHPrimaryOrange").opacity(0.5) :
                            isUnlocked ? Color("EHAccentGreen").opacity(0.3) :
                            Color("EHSoftGlow").opacity(0.1),
                            lineWidth: isCurrent ? 2 : 1
                        )
                )
        )
        .opacity(isUnlocked ? 1.0 : 0.7)
    }
}

