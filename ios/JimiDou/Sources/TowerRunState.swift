import Foundation
import UIKit

enum TowerTag: String, CaseIterable {
    case sonic = "SONIC"
    case combo = "COMBO"
    case titan = "TITAN"

    var label: String {
        switch self {
        case .sonic: return "声波流"
        case .combo: return "连击流"
        case .titan: return "重装流"
        }
    }

    var color: UInt32 {
        switch self {
        case .sonic: return 0xFFF5A623
        case .combo: return 0xFF38D9E8
        case .titan: return 0xFFE84855
        }
    }
}

enum TowerSkin: String, CaseIterable {
    case `default` = "DEFAULT"
    case bandageWar = "BANDAGE_WAR"
    case cyberNeon = "CYBER_NEON"
    case darkThrone = "DARK_THRONE"

    var title: String {
        switch self {
        case .default: return "原版毛色"
        case .bandageWar: return "战损绷带风"
        case .cyberNeon: return "赛博霓虹猫"
        case .darkThrone: return "暗金哈基米王"
        }
    }

    var unlockHint: String {
        switch self {
        case .default: return "默认原生外观"
        case .bandageWar: return "累计击败 10 个 Boss 解锁"
        case .cyberNeon: return "触发任意流派觉醒解锁"
        case .darkThrone: return "通关苦难 3 级以上解锁"
        }
    }

    var accent: UInt32 {
        switch self {
        case .default: return 0xFFF4EFE6
        case .bandageWar: return 0xFFE84855
        case .cyberNeon: return 0xFF38D9E8
        case .darkThrone: return 0xFFFFD166
        }
    }
}

enum TowerRelicId: Int, CaseIterable {
    case lungCapacity = 0, echoResonance, catnipFocus, sonicVamp
    case stressReaction, cheatPaw, lightningStep, frenzyClaw
    case nineLives, ironFur, thornGuard, titanBody

    var title: String {
        switch self {
        case .lungCapacity: return "肺活量惊人"
        case .echoResonance: return "回声共鸣"
        case .catnipFocus: return "猫薄荷聚气"
        case .sonicVamp: return "音波回响"
        case .stressReaction: return "应激反应"
        case .cheatPaw: return "老千猫爪"
        case .lightningStep: return "电光猫步"
        case .frenzyClaw: return "疯猫乱舞"
        case .nineLives: return "九命猫魂"
        case .ironFur: return "铁布衫猫毛"
        case .thornGuard: return "荆棘哈气"
        case .titanBody: return "重装体魄"
        }
    }

    var desc: String {
        switch self {
        case .lungCapacity: return "哈气与老吴声波范围 +30%"
        case .echoResonance: return "老吴声波伤害 +22%，弹道加速"
        case .catnipFocus: return "蓄力速度 +45%，释放额外回能"
        case .sonicVamp: return "声波命中回复 4% 已损生命"
        case .stressReaction: return "受击自动触发震退反击波"
        case .cheatPaw: return "普攻 22% 概率暴击连斩并回能"
        case .lightningStep: return "移速 +15%，翻滚冷却 -20%"
        case .frenzyClaw: return "近战伤害 +18%，连击窗口延长"
        case .nineLives: return "最大生命 +18% 并回血"
        case .ironFur: return "受击减伤 +12%，撼地附带霸体"
        case .thornGuard: return "哈气弹反额外反弹 22 伤害"
        case .titanBody: return "体型 +12%，撼地范围 +20%"
        }
    }

    var tag: TowerTag {
        switch self {
        case .lungCapacity, .echoResonance, .catnipFocus, .sonicVamp: return .sonic
        case .stressReaction, .cheatPaw, .lightningStep, .frenzyClaw: return .combo
        case .nineLives, .ironFur, .thornGuard, .titanBody: return .titan
        }
    }

    var shortIcon: String {
        switch self {
        case .lungCapacity: return "扩音"
        case .echoResonance: return "共鸣"
        case .catnipFocus: return "聚气"
        case .sonicVamp: return "吸血"
        case .stressReaction: return "应激"
        case .cheatPaw: return "老千"
        case .lightningStep: return "疾步"
        case .frenzyClaw: return "乱舞"
        case .nineLives: return "九命"
        case .ironFur: return "铁毛"
        case .thornGuard: return "荆棘"
        case .titanBody: return "泰坦"
        }
    }
}

enum TowerEventId: Int, CaseIterable {
    case gambleFish = 0, redTempPact, straySupply

    var title: String {
        switch self {
        case .gambleFish: return "赌命小鱼干"
        case .redTempPact: return "红温契约"
        case .straySupply: return "流浪猫补给站"
        }
    }

    var desc: String {
        switch self {
        case .gambleFish: return "扣除当前 30% 生命，换取金色传说禁卡爆发技！"
        case .redTempPact: return "下层攻击 +50% 但禁用哈气防御，胜利后额外赐福！"
        case .straySupply: return "热心流浪猫分你烤鱼：立即回复 35% 生命！"
        }
    }

    var acceptLabel: String {
        switch self {
        case .gambleFish: return "接受赌局（-30%血）"
        case .redTempPact: return "签下契约（+50%攻）"
        case .straySupply: return "欣然收下（+35%血）"
        }
    }

    var declineLabel: String {
        switch self {
        case .gambleFish: return "婉拒离开"
        case .redTempPact: return "稳妥拒签"
        case .straySupply: return "继续赶路"
        }
    }
}

enum DailyRule: Int, CaseIterable {
    case oneHitAshura = 0, autoSubwoofer, giantArena, moonWalk, minimalist

    var title: String {
        switch self {
        case .oneHitAshura: return "一击必杀修罗场"
        case .autoSubwoofer: return "全自动低音炮"
        case .giantArena: return "巨人国擂台"
        case .moonWalk: return "月球漫步"
        case .minimalist: return "极简主义"
        }
    }

    var desc: String {
        switch self {
        case .oneHitAshura: return "双方血量锁定 1 点 · 开局 2 层护盾 · 闪避冷却减半"
        case .autoSubwoofer: return "双方回能 +300% · 声波与哈气冷却归零"
        case .giantArena: return "双方体型 1.8 倍 · 重力增加 · 每次落地全屏震动"
        case .moonWalk: return "重力降低 60% · 滞空极长 · 空中伤害翻倍"
        case .minimalist: return "仅保留爪击与位移 · 所有伤害提升 200%"
        }
    }
}

final class SeededRandom {
    private var s: Int64
    init(seed: Int64) {
        let v = seed % 2147483647
        self.s = v == 0 ? 1234567 : abs(v)
    }
    func nextFloat() -> Float {
        s = (s * 16807) % 2147483647
        return Float(s - 1) / 2147483646.0
    }
    func nextInt(_ bound: Int) -> Int {
        guard bound > 0 else { return 0 }
        return Int(nextFloat() * Float(bound)) % bound
    }
}

final class TowerRunState {
    var floor: Int = 1
    var bossesDefeated: Int = 0
    var maxComboThisRun: Int = 0
    var savedPlayerAura: Float = -1
    var savedPlayerMaxAura: Float = 500

    var relics: [TowerRelicId: Int] = [:]
    var relicOrder: [TowerRelicId] = []
    var awakenedTag: TowerTag? = nil

    var forbidGuardNextFloor: Bool = false
    var redPactDmgBuff: Bool = false
    var extraBlessingPending: Bool = false
    var forbiddenCardReady: Bool = false
    var stressReactionCd: Float = 0

    var tormentLevel: Int = 0
    var isDailyMode: Bool = false
    var dailyRule: DailyRule? = nil
    var dailyRng: SeededRandom? = nil
    var runElapsedSec: Float = 0
    var blessingsRefreshLeft: Int = 0
    var lastStubbornUsed: Bool = false
    var lastFishEarned: Int = 0
    var dualBossPending: Bool = false

    var currentChoices: [TowerRelicId] = []
    var currentEvent: TowerEventId = .gambleFish

    func startNewRun(meta: MetaProgressionManager, daily: Bool) {
        floor = 1
        bossesDefeated = 0
        maxComboThisRun = 0
        savedPlayerAura = -1
        savedPlayerMaxAura = 500 * meta.getInitialHpBonusMult()
        relics.removeAll()
        relicOrder.removeAll()
        awakenedTag = nil
        forbidGuardNextFloor = false
        redPactDmgBuff = false
        extraBlessingPending = false
        forbiddenCardReady = false
        stressReactionCd = 0
        currentChoices.removeAll()

        isDailyMode = daily
        tormentLevel = daily ? 0 : meta.selectedTorment
        runElapsedSec = 0
        blessingsRefreshLeft = meta.getTalentLevel(.insider)
        lastStubbornUsed = false
        lastFishEarned = 0
        dualBossPending = false

        if daily {
            let seed = MetaProgressionManager.todaySeed()
            dailyRng = SeededRandom(seed: seed)
            let rules = DailyRule.allCases
            dailyRule = rules[Int(abs(seed)) % rules.count]
        } else {
            dailyRng = nil
            dailyRule = nil
        }
    }

    func getCount(_ id: TowerRelicId) -> Int { relics[id] ?? 0 }

    func getTagCount(_ tag: TowerTag) -> Int {
        var total = 0
        for (k, v) in relics where k.tag == tag { total += v }
        return total
    }

    func addRelic(_ id: TowerRelicId, player: CatFighter?) -> Bool {
        let prev = getCount(id)
        relics[id] = prev + 1
        if prev == 0 { relicOrder.append(id) }

        if id == .nineLives, let p = player {
            let bonus = p.maxAura * 0.18
            p.maxAura += bonus
            p.aura = min(p.maxAura, p.aura + bonus * 1.25)
            savedPlayerMaxAura = p.maxAura
            savedPlayerAura = p.aura
        }

        var newlyAwakened = false
        if awakenedTag == nil && getTagCount(id.tag) >= 3 {
            awakenedTag = id.tag
            newlyAwakened = true
        }
        return newlyAwakened
    }

    func rollBlessingChoices() {
        currentChoices.removeAll()
        var pool = TowerRelicId.allCases
        for i in stride(from: pool.count - 1, through: 1, by: -1) {
            let j = dailyRng?.nextInt(i + 1) ?? Int.random(in: 0...i)
            pool.swapAt(i, j)
        }
        currentChoices = Array(pool.prefix(3))
    }

    func rollRandomEvent() {
        let all = TowerEventId.allCases
        let idx = dailyRng?.nextInt(all.count) ?? Int.random(in: 0..<all.count)
        currentEvent = all[idx]
    }

    func onFloorCleared(player: CatFighter?) {
        bossesDefeated += 1
        if let p = player {
            p.aura = min(p.maxAura, max(1, p.aura) + p.maxAura * 0.20)
            savedPlayerMaxAura = p.maxAura
            savedPlayerAura = p.aura
        }
    }

    func applyPlayerModifiers(_ player: CatFighter, meta: MetaProgressionManager) {
        player.towerSkin = meta.selectedSkin
        player.awakenedTag = awakenedTag
        player.towerScaleMult = (awakenedTag == .titan ? 1.35 : 1.0)
            * (1.0 + 0.12 * Float(getCount(.titanBody)))
            * (player.miniKittenMode ? 0.62 : 1.0)
        player.towerDmgMult = (redPactDmgBuff ? 1.50 : 1.0)
            * (1.0 + 0.18 * Float(getCount(.frenzyClaw)))
        player.towerDmgTakenMult = max(0.45, 1.0 - 0.12 * Float(getCount(.ironFur)))
        player.towerCdMult = pow(0.80, Float(getCount(.lightningStep)))
        player.towerEnergyMult = 1.0 + 0.25 * Float(getCount(.catnipFocus))
        player.towerMoveMult = 1.0 + 0.15 * Float(getCount(.lightningStep))

        if isDailyMode, let rule = dailyRule {
            switch rule {
            case .oneHitAshura:
                player.maxAura = 1; player.aura = 1; player.trailAura = 1
                player.shieldCharges = 2; player.towerCdMult *= 0.5
            case .autoSubwoofer:
                player.towerEnergyMult *= 4.0
            case .giantArena:
                player.towerScaleMult *= 1.80; player.gravityMult = 1.45
            case .moonWalk:
                player.gravityMult = 0.40
            case .minimalist:
                player.towerDmgMult *= 3.0
            }
        }
    }

    func generateNewspaperTitle() -> String {
        if awakenedTag == .sonic { return "《全屏声波拆迁办主任》" }
        if awakenedTag == .combo { return maxComboThisRun >= 12 ? "《无情五连鞭永动机》" : "《电弧残影猫拳宗师》" }
        if awakenedTag == .titan { return "《重装推土机猫皇》" }
        if maxComboThisRun >= 10 { return "《街头乱舞连击狂魔》" }
        if floor >= 5 { return "《哈基米试炼征服者》" }
        return "《便利店门口在逃小猫咪》"
    }
}
