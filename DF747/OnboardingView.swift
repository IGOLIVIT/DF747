//
//  OnboardingView.swift
//  DF747
//

import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var gameData: GameDataManager
    @Binding var isPresented: Bool
    @State private var currentPage = 0
    @State private var showContent = false
    
    var body: some View {
        ZStack {
            Color("EHBackgroundDark")
                .ignoresSafeArea()
            
            TabView(selection: $currentPage) {
                OnboardingPage(
                    title: "Step into the ember vault",
                    description: "Welcome to a mystical realm where glowing embers and ancient relics await. Play short trials in a dragon's treasury, gathering radiant fragments of power with every challenge you complete.",
                    gradientColors: [Color("EHPrimaryOrange").opacity(0.3), Color("EHBackgroundDark")],
                    pageIndex: 0
                )
                .tag(0)
                
                OnboardingPage(
                    title: "Each trial is a new challenge",
                    description: "Test your reaction speed, focus, and timing across different fast-paced games. Each trial is designed to sharpen your skills while immersing you in the ember glow.",
                    gradientColors: [Color("EHAccentGreen").opacity(0.3), Color("EHBackgroundDark")],
                    pageIndex: 1
                )
                .tag(1)
                
                OnboardingPage(
                    title: "Grow your ember hoard",
                    description: "Collect shards, crystals, and ancient sigils to unlock higher relic tiers. Every fragment brings you closer to becoming an Eternal Ember Sage.",
                    gradientColors: [Color("EHSoftGlow").opacity(0.2), Color("EHBackgroundDark")],
                    pageIndex: 2,
                    isLastPage: true,
                    onBegin: {
                        gameData.hasCompletedOnboarding = true
                        withAnimation {
                            isPresented = false
                        }
                    }
                )
                .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(PageIndexViewStyle(backgroundDisplayMode: .always))
            
            VStack {
                HStack {
                    Spacer()
                    if currentPage < 2 {
                        Button(action: {
                            gameData.hasCompletedOnboarding = true
                            withAnimation {
                                isPresented = false
                            }
                        }) {
                            Text("Skip")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(Color("EHSoftGlow"))
                                .padding(.horizontal, 20)
                                .padding(.vertical, 10)
                        }
                        .padding(.top, 50)
                        .padding(.trailing, 20)
                    }
                }
                Spacer()
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                showContent = true
            }
        }
    }
}

struct OnboardingPage: View {
    let title: String
    let description: String
    let gradientColors: [Color]
    let pageIndex: Int
    var isLastPage: Bool = false
    var onBegin: (() -> Void)? = nil
    
    @State private var contentOpacity: Double = 0
    @State private var contentOffset: CGFloat = 30
    
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: gradientColors),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Spacer()
                
                VStack(spacing: 20) {
                    Text(title)
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                        .padding(.horizontal, 30)
                    
                    Text(description)
                        .font(.system(size: 17, weight: .regular))
                        .foregroundColor(.white.opacity(0.9))
                        .multilineTextAlignment(.center)
                        .lineSpacing(6)
                        .padding(.horizontal, 40)
                }
                .opacity(contentOpacity)
                .offset(y: contentOffset)
                
                Spacer()
                
                if isLastPage, let beginAction = onBegin {
                    Button(action: beginAction) {
                        Text("Start playing")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Color("EHBackgroundDark"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color("EHPrimaryOrange"))
                            .cornerRadius(12)
                            .shadow(color: Color("EHPrimaryOrange").opacity(0.4), radius: 10, x: 0, y: 5)
                    }
                    .padding(.horizontal, 40)
                    .padding(.bottom, 50)
                    .opacity(contentOpacity)
                } else {
                    Spacer()
                        .frame(height: 100)
                }
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8).delay(Double(pageIndex) * 0.1)) {
                contentOpacity = 1
                contentOffset = 0
            }
        }
    }
}

