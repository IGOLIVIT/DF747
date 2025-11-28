//
//  GameDataManager.swift
//  DF747
//

import SwiftUI
import Combine

enum DifficultyLevel: String, CaseIterable {
    case easy = "Easy"
    case normal = "Normal"
    case hard = "Hard"
    
    var displayName: String {
        switch self {
        case .easy: return "Easy"
        case .normal: return "Normal"
        case .hard: return "Hard"
        }
    }
    
    var color: String {
        switch self {
        case .easy: return "EHAccentGreen"
        case .normal: return "EHPrimaryOrange"
        case .hard: return "red"
        }
    }
}

class GameDataManager: ObservableObject {
    // MARK: - Onboarding
    @Published var hasCompletedOnboarding: Bool {
        didSet { UserDefaults.standard.set(hasCompletedOnboarding, forKey: "hasCompletedOnboarding") }
    }
    
    // MARK: - Resources
    @Published var totalEmberShards: Int {
        didSet { UserDefaults.standard.set(totalEmberShards, forKey: "totalEmberShards") }
    }
    @Published var totalDragonCrystals: Int {
        didSet { UserDefaults.standard.set(totalDragonCrystals, forKey: "totalDragonCrystals") }
    }
    @Published var totalAncientSigils: Int {
        didSet { UserDefaults.standard.set(totalAncientSigils, forKey: "totalAncientSigils") }
    }
    
    // MARK: - Flame Path Sprint Stats
    @Published var flamePathGamesPlayed: Int {
        didSet { UserDefaults.standard.set(flamePathGamesPlayed, forKey: "flamePathGamesPlayed") }
    }
    @Published var flamePathBestScore: Int {
        didSet { UserDefaults.standard.set(flamePathBestScore, forKey: "flamePathBestScore") }
    }
    @Published var flamePathLastScore: Int {
        didSet { UserDefaults.standard.set(flamePathLastScore, forKey: "flamePathLastScore") }
    }
    @Published var flamePathBestAccuracy: Double {
        didSet { UserDefaults.standard.set(flamePathBestAccuracy, forKey: "flamePathBestAccuracy") }
    }
    
    // MARK: - Rune Order Rush Stats
    @Published var runeOrderGamesPlayed: Int {
        didSet { UserDefaults.standard.set(runeOrderGamesPlayed, forKey: "runeOrderGamesPlayed") }
    }
    @Published var runeOrderBestTime: Double {
        didSet { UserDefaults.standard.set(runeOrderBestTime, forKey: "runeOrderBestTime") }
    }
    @Published var runeOrderLastTime: Double {
        didSet { UserDefaults.standard.set(runeOrderLastTime, forKey: "runeOrderLastTime") }
    }
    @Published var runeOrderLeastMistakes: Int {
        didSet { UserDefaults.standard.set(runeOrderLeastMistakes, forKey: "runeOrderLeastMistakes") }
    }
    @Published var runeOrderLastScore: Int {
        didSet { UserDefaults.standard.set(runeOrderLastScore, forKey: "runeOrderLastScore") }
    }
    
    // MARK: - Crystal Sync Pulse Stats
    @Published var crystalSyncGamesPlayed: Int {
        didSet { UserDefaults.standard.set(crystalSyncGamesPlayed, forKey: "crystalSyncGamesPlayed") }
    }
    @Published var crystalSyncBestPrecision: Double {
        didSet { UserDefaults.standard.set(crystalSyncBestPrecision, forKey: "crystalSyncBestPrecision") }
    }
    @Published var crystalSyncLastPrecision: Double {
        didSet { UserDefaults.standard.set(crystalSyncLastPrecision, forKey: "crystalSyncLastPrecision") }
    }
    @Published var crystalSyncLastScore: Int {
        didSet { UserDefaults.standard.set(crystalSyncLastScore, forKey: "crystalSyncLastScore") }
    }
    
    // MARK: - Overall Stats
    @Published var totalPlaySessions: Int {
        didSet { UserDefaults.standard.set(totalPlaySessions, forKey: "totalPlaySessions") }
    }
    @Published var totalTimeSpentSeconds: Int {
        didSet { UserDefaults.standard.set(totalTimeSpentSeconds, forKey: "totalTimeSpentSeconds") }
    }
    @Published var lastSessionDate: String {
        didSet { UserDefaults.standard.set(lastSessionDate, forKey: "lastSessionDate") }
    }
    @Published var highestHoardLevel: Int {
        didSet { UserDefaults.standard.set(highestHoardLevel, forKey: "highestHoardLevel") }
    }
    
    // MARK: - Difficulty Settings
    @Published var flamePathDifficulty: DifficultyLevel = .normal
    @Published var runeOrderDifficulty: DifficultyLevel = .normal
    @Published var crystalSyncDifficulty: DifficultyLevel = .normal
    
    // MARK: - Initialization
    init() {
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
        self.totalEmberShards = UserDefaults.standard.integer(forKey: "totalEmberShards")
        self.totalDragonCrystals = UserDefaults.standard.integer(forKey: "totalDragonCrystals")
        self.totalAncientSigils = UserDefaults.standard.integer(forKey: "totalAncientSigils")
        
        self.flamePathGamesPlayed = UserDefaults.standard.integer(forKey: "flamePathGamesPlayed")
        self.flamePathBestScore = UserDefaults.standard.integer(forKey: "flamePathBestScore")
        self.flamePathLastScore = UserDefaults.standard.integer(forKey: "flamePathLastScore")
        self.flamePathBestAccuracy = UserDefaults.standard.double(forKey: "flamePathBestAccuracy")
        
        self.runeOrderGamesPlayed = UserDefaults.standard.integer(forKey: "runeOrderGamesPlayed")
        self.runeOrderBestTime = UserDefaults.standard.object(forKey: "runeOrderBestTime") as? Double ?? Double.greatestFiniteMagnitude
        self.runeOrderLastTime = UserDefaults.standard.double(forKey: "runeOrderLastTime")
        self.runeOrderLeastMistakes = UserDefaults.standard.object(forKey: "runeOrderLeastMistakes") as? Int ?? Int.max
        self.runeOrderLastScore = UserDefaults.standard.integer(forKey: "runeOrderLastScore")
        
        self.crystalSyncGamesPlayed = UserDefaults.standard.integer(forKey: "crystalSyncGamesPlayed")
        self.crystalSyncBestPrecision = UserDefaults.standard.double(forKey: "crystalSyncBestPrecision")
        self.crystalSyncLastPrecision = UserDefaults.standard.double(forKey: "crystalSyncLastPrecision")
        self.crystalSyncLastScore = UserDefaults.standard.integer(forKey: "crystalSyncLastScore")
        
        self.totalPlaySessions = UserDefaults.standard.integer(forKey: "totalPlaySessions")
        self.totalTimeSpentSeconds = UserDefaults.standard.integer(forKey: "totalTimeSpentSeconds")
        self.lastSessionDate = UserDefaults.standard.string(forKey: "lastSessionDate") ?? ""
        self.highestHoardLevel = UserDefaults.standard.integer(forKey: "highestHoardLevel")
    }
    
    // MARK: - Computed Properties
    var emberHoardLevel: Int {
        let totalValue = totalEmberShards + (totalDragonCrystals * 2) + (totalAncientSigils * 3)
        return totalValue / 100
    }
    
    var progressToNextLevel: Double {
        let totalValue = totalEmberShards + (totalDragonCrystals * 2) + (totalAncientSigils * 3)
        let currentLevelThreshold = emberHoardLevel * 100
        let remainder = totalValue - currentLevelThreshold
        return Double(remainder) / 100.0
    }
    
    var totalGamesPlayed: Int {
        flamePathGamesPlayed + runeOrderGamesPlayed + crystalSyncGamesPlayed
    }
    
    // MARK: - Relic Tiers
    struct RelicTier {
        let name: String
        let requiredLevel: Int
        let description: String
    }
    
    let relicTiers: [RelicTier] = [
        RelicTier(name: "Ember Initiate", requiredLevel: 0, description: "Your journey begins in the glowing embers"),
        RelicTier(name: "Hoard Keeper", requiredLevel: 5, description: "You've proven your dedication to the trials"),
        RelicTier(name: "Vault Warden", requiredLevel: 15, description: "Guardian of precious treasures and secrets"),
        RelicTier(name: "Relic Guardian", requiredLevel: 30, description: "Master of the ancient ember challenges"),
        RelicTier(name: "Eternal Ember Sage", requiredLevel: 50, description: "Ultimate keeper of the mystical hoard")
    ]
    
    func currentTier() -> RelicTier {
        let level = emberHoardLevel
        for tier in relicTiers.reversed() {
            if level >= tier.requiredLevel {
                return tier
            }
        }
        return relicTiers[0]
    }
    
    // MARK: - Game Actions
    func addEmberShards(_ amount: Int) {
        totalEmberShards += amount
        updateHighestLevel()
    }
    
    func addDragonCrystals(_ amount: Int) {
        totalDragonCrystals += amount
        updateHighestLevel()
    }
    
    func addAncientSigils(_ amount: Int) {
        totalAncientSigils += amount
        updateHighestLevel()
    }
    
    func recordFlamePathGame(score: Int, accuracy: Double, shardsEarned: Int) {
        flamePathGamesPlayed += 1
        flamePathLastScore = score
        if score > flamePathBestScore {
            flamePathBestScore = score
        }
        if accuracy > flamePathBestAccuracy {
            flamePathBestAccuracy = accuracy
        }
        addEmberShards(shardsEarned)
        incrementSession()
    }
    
    func recordRuneOrderGame(time: Double, mistakes: Int, crystalsEarned: Int, score: Int) {
        runeOrderGamesPlayed += 1
        runeOrderLastTime = time
        runeOrderLastScore = score
        if time < runeOrderBestTime && mistakes == 0 {
            runeOrderBestTime = time
        }
        if mistakes < runeOrderLeastMistakes {
            runeOrderLeastMistakes = mistakes
        }
        addDragonCrystals(crystalsEarned)
        incrementSession()
    }
    
    func recordCrystalSyncGame(precision: Double, sigilsEarned: Int, score: Int) {
        crystalSyncGamesPlayed += 1
        crystalSyncLastPrecision = precision
        crystalSyncLastScore = score
        if precision > crystalSyncBestPrecision {
            crystalSyncBestPrecision = precision
        }
        addAncientSigils(sigilsEarned)
        incrementSession()
    }
    
    private func incrementSession() {
        totalPlaySessions += 1
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        lastSessionDate = dateFormatter.string(from: Date())
    }
    
    func addPlayTime(seconds: Int) {
        totalTimeSpentSeconds += seconds
    }
    
    private func updateHighestLevel() {
        let currentLevel = emberHoardLevel
        if currentLevel > highestHoardLevel {
            highestHoardLevel = currentLevel
        }
    }
    
    // MARK: - Reset
    func resetAllProgress() {
        UserDefaults.standard.removeObject(forKey: "hasCompletedOnboarding")
        UserDefaults.standard.removeObject(forKey: "totalEmberShards")
        UserDefaults.standard.removeObject(forKey: "totalDragonCrystals")
        UserDefaults.standard.removeObject(forKey: "totalAncientSigils")
        UserDefaults.standard.removeObject(forKey: "flamePathGamesPlayed")
        UserDefaults.standard.removeObject(forKey: "flamePathBestScore")
        UserDefaults.standard.removeObject(forKey: "flamePathLastScore")
        UserDefaults.standard.removeObject(forKey: "flamePathBestAccuracy")
        UserDefaults.standard.removeObject(forKey: "runeOrderGamesPlayed")
        UserDefaults.standard.removeObject(forKey: "runeOrderBestTime")
        UserDefaults.standard.removeObject(forKey: "runeOrderLastTime")
        UserDefaults.standard.removeObject(forKey: "runeOrderLeastMistakes")
        UserDefaults.standard.removeObject(forKey: "runeOrderLastScore")
        UserDefaults.standard.removeObject(forKey: "crystalSyncGamesPlayed")
        UserDefaults.standard.removeObject(forKey: "crystalSyncBestPrecision")
        UserDefaults.standard.removeObject(forKey: "crystalSyncLastPrecision")
        UserDefaults.standard.removeObject(forKey: "crystalSyncLastScore")
        UserDefaults.standard.removeObject(forKey: "totalPlaySessions")
        UserDefaults.standard.removeObject(forKey: "totalTimeSpentSeconds")
        UserDefaults.standard.removeObject(forKey: "lastSessionDate")
        UserDefaults.standard.removeObject(forKey: "highestHoardLevel")
        
        hasCompletedOnboarding = false
        totalEmberShards = 0
        totalDragonCrystals = 0
        totalAncientSigils = 0
        flamePathGamesPlayed = 0
        flamePathBestScore = 0
        flamePathLastScore = 0
        flamePathBestAccuracy = 0.0
        runeOrderGamesPlayed = 0
        runeOrderBestTime = Double.greatestFiniteMagnitude
        runeOrderLastTime = 0.0
        runeOrderLeastMistakes = Int.max
        runeOrderLastScore = 0
        crystalSyncGamesPlayed = 0
        crystalSyncBestPrecision = 0.0
        crystalSyncLastPrecision = 0.0
        crystalSyncLastScore = 0
        totalPlaySessions = 0
        totalTimeSpentSeconds = 0
        lastSessionDate = ""
        highestHoardLevel = 0
    }
}

