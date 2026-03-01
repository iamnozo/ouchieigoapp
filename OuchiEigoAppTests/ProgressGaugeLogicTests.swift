import Testing
import Foundation
@testable import OuchiEigoApp

/// ProgressGaugeView のロジック部分を関数化してテスト
private func milestone(for hours: Double) -> String {
    let h = Int(hours)
    if h < 10 { return "はじめの一歩" }
    if h < 50 { return "コツコツ積み上げ中" }
    if h < 100 { return "いい調子！" }
    if h < 300 { return "ぐんぐん積み重ね中" }
    if h < 500 { return "すごい記録！" }
    if h < 1000 { return "英語が日常に" }
    if h < 2000 { return "大きな積み重ね！" }
    if h < 3000 { return "英語の達人への道" }
    if h < 5000 { return "圧巻の記録！" }
    return "レジェンド！"
}

private func remainingText(totalHours: Double, goalHours: Int) -> String? {
    let remaining = Double(goalHours) - totalHours
    guard remaining > 0 else { return nil }
    return "目標まであと \(Int(remaining)) 時間"
}

private func gaugeProgress(totalHours: Double, goalHours: Int, progress: Double) -> Double {
    if goalHours > 0 && totalHours <= Double(goalHours) {
        return progress
    }
    let tiers: [Double] = [100, 500, 1000, 2000, 3000, 5000, 10000]
    let currentTier = tiers.last(where: { totalHours >= $0 }) ?? 0
    let nextTier = tiers.first(where: { $0 > totalHours }) ?? (currentTier + 1000)
    guard nextTier > currentTier else { return 1.0 }
    return (totalHours - currentTier) / (nextTier - currentTier)
}

@Suite("ProgressGaugeView - Milestone Text")
struct ProgressGaugeMilestoneTests {

    @Test func zeroHours() { #expect(milestone(for: 0) == "はじめの一歩") }
    @Test func fiftyHours() { #expect(milestone(for: 50) == "いい調子！") }
    @Test func twoThousandHours() { #expect(milestone(for: 2000) == "英語の達人への道") }
    @Test func fiveThousandHours() { #expect(milestone(for: 5000) == "レジェンド！") }
}

@Suite("ProgressGaugeView - Remaining Text")
struct ProgressGaugeRemainingTests {

    @Test func showsRemaining() {
        #expect(remainingText(totalHours: 500, goalHours: 2000) == "目標まであと 1500 時間")
    }

    @Test func nilAtGoal() {
        #expect(remainingText(totalHours: 2000, goalHours: 2000) == nil)
    }

    @Test func nilWhenExceeded() {
        #expect(remainingText(totalHours: 3000, goalHours: 2000) == nil)
    }
}

@Suite("ProgressGaugeView - Gauge Progress")
struct ProgressGaugeProgressTests {

    @Test func normalProgress() {
        let p = gaugeProgress(totalHours: 500, goalHours: 2000, progress: 0.25)
        #expect(p == 0.25)
    }

    @Test func beyondGoalUsesTiers() {
        let p = gaugeProgress(totalHours: 2500, goalHours: 2000, progress: 1.0)
        #expect(abs(p - 0.5) < 0.01) // (2500-2000)/(3000-2000) = 0.5
    }

    @Test func highTier() {
        let p = gaugeProgress(totalHours: 5500, goalHours: 2000, progress: 1.0)
        #expect(abs(p - 0.1) < 0.01) // (5500-5000)/(10000-5000) = 0.1
    }
}
