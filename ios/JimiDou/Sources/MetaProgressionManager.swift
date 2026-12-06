import Foundation

final class MetaProgressionManager {
    enum TalentId: Int, CaseIterable {
        case bigAppetite = 0, cheatHand, insider, catnipBody, lastStubborn

        var title: String {
            switch self {
            case .bigAppetite: return "大胃王"
            case .cheatHand: return "老千手法"
            case .insider: return "关系户"
            case .catnipBody: return "猫薄荷体质"
            case .lastStubborn: return "最后倔强"
            }
        }

        var desc: String {
            switch self {
            case .bigAppetite: return "初始最大生命值 +10% / +20% / +30%"
            case .cheatHand: return "开局高能充能/首牌免费，上限 +1/+2/+3"
            case .insider: return "哈基米赐福三选一每局免费刷新 1/2/3 次"
            case .catnipBody: return "能量自动恢复速度 +8% / +16% / +25%"
            case .lastStubborn: return "每局濒死自动复活1次（回30%血并变小奶猫）"
            }
        }

        var costs: [Int] {
            switch self {
            case .bigAppetite: return [30, 70, 130]
            case .cheatHand: return [35, 80, 140]
            case .insider: return [30, 65, 120]
            case .catnipBody: return [35, 75, 135]
            case .lastStubborn: return [60, 120, 200]
            }
        }
    }

    var driedFish: Int = 0
    var bestFloor: Int = 0
    var totalBossesKilled: Int = 0
    var totalHissCount: Int = 0
    var normalTowerCleared: Bool = false
    var maxTormentUnlocked: Int = 1
    var selectedTorment: Int = 0

    var talentLevels: [TalentId: Int] = [:]
    var unlockedAwakenings: Set<String> = []
    var unlockedSkins: Set<String> = [TowerSkin.default.rawValue]
    var selectedSkin: TowerSkin = .default

    var dailyDateKey: String = ""
    var dailyBestFloor: Int = 0
    var dailyBestTimeSec: Float = 0

    static func todayDateKey() -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyyMMdd"
        return f.string(from: Date())
    }

    static func todaySeed() -> Int64 {
        return Int64(todayDateKey()) ?? 20261206
    }

    func load() {
        let d = UserDefaults.standard
        driedFish = d.integer(forKey: "jimidou_dried_fish")
        bestFloor = d.integer(forKey: "jimidou_best_floor")
        totalBossesKilled = d.integer(forKey: "jimidou_total_bosses")
        totalHissCount = d.integer(forKey: "jimidou_total_hiss")
        normalTowerCleared = d.bool(forKey: "jimidou_normal_cleared")
        maxTormentUnlocked = max(1, min(10, d.integer(forKey: "jimidou_max_torment")))
        selectedTorment = max(0, min(maxTormentUnlocked, d.integer(forKey: "jimidou_sel_torment")))
        if !normalTowerCleared { selectedTorment = 0 }

        for t in TalentId.allCases {
            talentLevels[t] = max(0, min(3, d.integer(forKey: "jimidou_talent_\(t.rawValue)")))
        }
        let awArr = d.stringArray(forKey: "jimidou_awakenings") ?? []
        unlockedAwakenings = Set(awArr)
        if let rawSkin = d.string(forKey: "jimidou_sel_skin"), let sk = TowerSkin(rawValue: rawSkin) {
            selectedSkin = sk
        } else {
            selectedSkin = .default
        }

        let today = MetaProgressionManager.todayDateKey()
        let savedDate = d.string(forKey: "jimidou_daily_date") ?? today
        if savedDate != today {
            dailyDateKey = today
            dailyBestFloor = 0
            dailyBestTimeSec = 0
        } else {
            dailyDateKey = savedDate
            dailyBestFloor = d.integer(forKey: "jimidou_daily_floor")
            dailyBestTimeSec = d.float(forKey: "jimidou_daily_time")
        }
        refreshSkinUnlocks()
    }

    func save() {
        let d = UserDefaults.standard
        d.set(driedFish, forKey: "jimidou_dried_fish")
        d.set(bestFloor, forKey: "jimidou_best_floor")
        d.set(totalBossesKilled, forKey: "jimidou_total_bosses")
        d.set(totalHissCount, forKey: "jimidou_total_hiss")
        d.set(normalTowerCleared, forKey: "jimidou_normal_cleared")
        d.set(maxTormentUnlocked, forKey: "jimidou_max_torment")
        d.set(selectedTorment, forKey: "jimidou_sel_torment")
        for t in TalentId.allCases {
            d.set(getTalentLevel(t), forKey: "jimidou_talent_\(t.rawValue)")
        }
        d.set(Array(unlockedAwakenings), forKey: "jimidou_awakenings")
        d.set(selectedSkin.rawValue, forKey: "jimidou_sel_skin")
        d.set(dailyDateKey, forKey: "jimidou_daily_date")
        d.set(dailyBestFloor, forKey: "jimidou_daily_floor")
        d.set(dailyBestTimeSec, forKey: "jimidou_daily_time")
    }

    func getTalentLevel(_ id: TalentId) -> Int { talentLevels[id] ?? 0 }

    func getUpgradeCost(_ id: TalentId) -> Int {
        let lv = getTalentLevel(id)
        return lv >= 3 ? -1 : id.costs[lv]
    }

    func tryUpgradeTalent(_ id: TalentId) -> Bool {
        let lv = getTalentLevel(id)
        guard lv < 3 else { return false }
        let cost = id.costs[lv]
        guard driedFish >= cost else { return false }
        driedFish -= cost
        talentLevels[id] = lv + 1
        save()
        return true
    }

    func refreshSkinUnlocks() {
        unlockedSkins = [TowerSkin.default.rawValue]
        if totalBossesKilled >= 10 { unlockedSkins.insert(TowerSkin.bandageWar.rawValue) }
        if !unlockedAwakenings.isEmpty { unlockedSkins.insert(TowerSkin.cyberNeon.rawValue) }
        if maxTormentUnlocked >= 4 { unlockedSkins.insert(TowerSkin.darkThrone.rawValue) }
        if !unlockedSkins.contains(selectedSkin.rawValue) { selectedSkin = .default }
    }

    func cycleSkin(_ delta: Int) {
        let all = TowerSkin.allCases
        var idx = all.firstIndex(of: selectedSkin) ?? 0
        for _ in 0..<all.count {
            idx = (idx + delta + all.count) % all.count
            if unlockedSkins.contains(all[idx].rawValue) {
                selectedSkin = all[idx]
                save()
                return
            }
        }
    }

    func selectSkinIfUnlocked(_ skin: TowerSkin) {
        if unlockedSkins.contains(skin.rawValue) {
            selectedSkin = skin
            save()
        }
    }

    func cycleTorment(_ delta: Int) {
        guard normalTowerCleared else { selectedTorment = 0; return }
        let count = maxTormentUnlocked + 1
        selectedTorment = (selectedTorment + delta + count) % count
        save()
    }

    func settleTowerRun(reachedFloor: Int, bossesDefeated: Int, maxCombo: Int,
                        hpRatio: Float, isDaily: Bool, elapsedSec: Float) -> Int {
        var fish = bossesDefeated * 14 + maxCombo * 2 + Int(round(max(0, hpRatio) * 20))
        if selectedTorment > 0 { fish = Int(round(Float(fish) * (1 + Float(selectedTorment) * 0.15))) }
        if isDaily {
            fish = Int(round(Float(fish) * 1.30))
            let today = MetaProgressionManager.todayDateKey()
            if today != dailyDateKey {
                dailyDateKey = today; dailyBestFloor = 0; dailyBestTimeSec = 0
            }
            if reachedFloor > dailyBestFloor {
                dailyBestFloor = reachedFloor; dailyBestTimeSec = elapsedSec
            } else if reachedFloor == dailyBestFloor && (dailyBestTimeSec <= 0 || elapsedSec < dailyBestTimeSec) {
                dailyBestTimeSec = elapsedSec
            }
        }
        fish = max(8, fish)
        driedFish += fish
        if reachedFloor > bestFloor { bestFloor = reachedFloor }
        refreshSkinUnlocks()
        save()
        return fish
    }

    func getInitialHpBonusMult() -> Float { 1.0 + Float(getTalentLevel(.bigAppetite)) * 0.10 }

    func getAutoEnergyPerSec() -> Float {
        let lv = getTalentLevel(.catnipBody)
        if lv == 1 { return 2.5 }
        if lv == 2 { return 5.0 }
        if lv == 3 { return 8.0 }
        return 0
    }
}
