import Foundation

protocol CatAiActions: AnyObject {
    func onFireLaoWu(_ ai: CatFighter)
    func onSlam(_ ai: CatFighter)
    func onHiss(_ ai: CatFighter)
    func onUltimate(_ ai: CatFighter)
    func onHeal(_ ai: CatFighter)
    func onDash()
}

final class CatAiController {
    enum DummyMode: Int, CaseIterable {
        case stand = 0
        case guardMode = 1
        case parryTrain = 2

        var label: String {
            switch self {
            case .stand: return "木桩"
            case .guardMode: return "自动哈气"
            case .parryTrain: return "弹反特训"
            }
        }
    }

    private var thinkTimer: Float = 0.55
    private var titanArmorTimer: Float = 0
    private var moveX: Float = 0
    private var moveY: Float = 0

    func reset() {
        thinkTimer = 0.50
        titanArmorTimer = 0
        moveX = 0
        moveY = 0
    }

    static func getTowerTier(_ floor: Int) -> Int {
        return ((floor - 1) % 5) + 1
    }

    static func configureTowerBoss(floor: Int, boss: CatFighter) {
        let tier = getTowerTier(floor)
        let loop = max(0, (floor - 1) / 5)
        boss.towerBossTier = tier
        boss.towerPhase2Rage = false
        let loopHpMult = 1.0 + Float(loop) * 0.18
        let loopDmgMult = 1.0 + Float(loop) * 0.10
        switch tier {
        case 2:
            boss.towerScaleMult = 0.85; boss.towerMoveMult = 1.24; boss.towerCdMult = 0.78
            boss.maxAura = 500 * loopHpMult
        case 3:
            boss.towerScaleMult = 1.35; boss.towerMoveMult = 0.88
            boss.maxAura = 500 * 1.28 * loopHpMult; boss.superArmorTimer = 1.0
        case 4:
            boss.towerScaleMult = 1.0; boss.towerEnergyMult = 1.75; boss.towerCdMult = 0.75
            boss.maxAura = 500 * 1.10 * loopHpMult
        case 5:
            boss.towerScaleMult = 1.18; boss.towerMoveMult = 1.08
            boss.maxAura = 500 * 1.28 * loopHpMult
        default:
            boss.towerScaleMult = 1.0; boss.maxAura = 500 * loopHpMult
        }
        boss.aura = boss.maxAura
        boss.trailAura = boss.maxAura
        boss.towerDmgMult = loopDmgMult
    }

    func updateTowerBossAi(dt: Float, floor: Int, w: CGFloat, enemy: CatFighter, p1: CatFighter,
                           waves: [CatRenderer.SonicWave], enemyHealCd: Float, actions: CatAiActions) {
        if enemy.state == .retreat || p1.state == .retreat { return }
        let tier = CatAiController.getTowerTier(floor)
        if tier == 3 {
            titanArmorTimer += dt
            if titanArmorTimer >= 9.5 {
                titanArmorTimer = 0
                enemy.superArmorTimer = max(enemy.superArmorTimer, 1.4)
            }
        } else if tier == 4 {
            enemy.codeEnergy = min(enemy.maxCodeEnergy, enemy.codeEnergy + dt * 11)
        } else if tier == 5 && !enemy.towerPhase2Rage && enemy.aura <= enemy.maxAura * 0.50 {
            enemy.towerPhase2Rage = true
            enemy.superArmorTimer = max(enemy.superArmorTimer, 1.8)
            enemy.towerMoveMult *= 1.14
            enemy.towerDmgMult *= 1.15
            enemy.towerCdMult *= 0.85
        }
        let effectiveStage = min(8, tier + (floor - 1) / 2 + (tier == 4 ? 2 : 0) + (enemy.towerPhase2Rage ? 3 : 0))
        updateArcadeAi(dt: dt, stageIndex: effectiveStage, w: Float(w), enemy: enemy, p1: p1, waves: waves, enemyHealCd: enemyHealCd, actions: actions)
        if tier == 4 && thinkTimer > 0.22 { thinkTimer = 0.22 }
    }

    func updateTrainingDummy(dt: Float, dummy: CatFighter, p1: CatFighter, mode: DummyMode, actions: CatAiActions) {
        if dummy.state == .idle && dummy.aura < dummy.maxAura {
            dummy.aura = min(dummy.maxAura, dummy.aura + dt * 24)
        }
        if mode == .guardMode {
            if (p1.state == .melee1 || p1.state == .slamLeap) && abs(p1.x - dummy.x) < 0.25 && dummy.hissCooldown <= 0 {
                actions.onHiss(dummy)
            }
        } else if mode == .parryTrain {
            thinkTimer -= dt
            if thinkTimer <= 0 && abs(p1.x - dummy.x) < 0.25 {
                thinkTimer = 1.6
                if dummy.slamCooldown <= 0 { actions.onSlam(dummy) }
                else { dummy.triggerMelee() }
            }
        }
    }

    func updateArcadeAi(dt: Float, stageIndex: Int, w: Float, enemy: CatFighter, p1: CatFighter,
                        waves: [CatRenderer.SonicWave], enemyHealCd: Float, actions: CatAiActions) {
        if enemy.state == .retreat || p1.state == .retreat { return }

        let dx = p1.x - enemy.x
        let dy = p1.y - enemy.y
        let distX = abs(dx)
        let distY = abs(dy)
        let toP1X: Float = dx >= 0 ? 1 : -1
        let toP1Y: Float = abs(dy) > 0.08 ? (dy > 0 ? 1 : -1) : 0

        if enemy.state == .laowuCharge {
            if enemy.chargeRatio >= min(0.95, 0.42 + Float(stageIndex) * 0.065) || distX < 0.18 {
                actions.onFireLaoWu(enemy)
            }
            return
        }

        enemy.setMoveInput(moveX, moveY)
        thinkTimer -= dt
        if thinkTimer > 0 { return }

        thinkTimer = max(0.18, 0.54 - Float(stageIndex) * 0.042) + Float.random(in: 0..<0.18)

        for wave in waves {
            if wave.fromLeft && abs(wave.laneY - enemy.y) < 0.20 && abs(wave.x - enemy.x * w) < w * 0.24 {
                moveX = 0
                moveY = enemy.y > 0.5 ? -1 : 1
                if Float.random(in: 0..<1) < 0.45 {
                    if enemy.triggerRoll(dirX: 0, dirY: moveY) { actions.onDash() }
                }
                return
            }
        }

        if enemy.codeEnergy >= enemy.maxCodeEnergy && distX < 0.35 {
            actions.onUltimate(enemy)
            return
        }

        if (p1.state == .slamLeap || p1.state == .melee3) && distX < 0.26 && distY < 0.30
            && enemy.hissCooldown <= 0 && Float.random(in: 0..<1) < min(0.68, 0.20 + Float(stageIndex) * 0.055) {
            actions.onHiss(enemy)
            return
        }

        if distY > 0.20 {
            moveX = distX > 0.25 ? toP1X * 0.7 : 0
            moveY = toP1Y
            return
        }

        if distX < 0.19 {
            moveX = 0; moveY = 0
            let r = Float.random(in: 0..<1)
            if r < 0.52 { enemy.triggerMelee() }
            else if r < 0.78 && enemy.slamCooldown <= 0 { actions.onSlam(enemy) }
            else if enemy.triggerRoll(dirX: -toP1X, dirY: Bool.random() ? 0.6 : -0.6) { actions.onDash() }
        } else if distX < 0.36 {
            let r = Float.random(in: 0..<1)
            if r < 0.38 && enemy.slamCooldown <= 0 { actions.onSlam(enemy) }
            else if r < 0.65 { moveX = toP1X; moveY = toP1Y }
            else if r < 0.85 { moveX = 0; moveY = 0; enemy.startChargeLaoWu() }
            else if enemy.isGrounded && Float.random(in: 0..<1) < 0.4 { enemy.triggerJump(); moveX = toP1X }
        } else {
            let r = Float.random(in: 0..<1)
            if enemy.aura < enemy.maxAura * 0.45 && enemyHealCd <= 0 && r < 0.22 {
                moveX = 0; moveY = 0
                actions.onHeal(enemy)
            } else if r < 0.55 { moveX = toP1X; moveY = toP1Y }
            else if r < 0.82 { moveX = 0; moveY = 0; enemy.startChargeLaoWu() }
            else if enemy.triggerRoll(dirX: toP1X, dirY: toP1Y) { actions.onDash() }
        }
    }
}
