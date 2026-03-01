import Foundation
import SwiftData

/// Encapsulates milestone achievement detection. Used by MilestoneViewModel
/// and potentially by other ViewModels that need streak/badge info.
@Observable
final class MilestoneService {
    var newMilestone: Milestone?
    var showToast = false
    var awardError: String?

    func checkAll(context: ModelContext, logService: InputLogService) {
        awardError = nil
        let existing = fetchExisting(context: context)
        checkHourMilestones(context: context, logService: logService, existing: existing)
        checkFirstOutput(context: context, existing: existing)
        checkStreakMilestones(context: context, logService: logService, existing: existing)
    }

    // MARK: - Hour milestones

    private func checkHourMilestones(context: ModelContext, logService: InputLogService, existing: [Milestone]) {
        let totalHours = logService.totalMinutes / 60

        for m in Milestone.hourMilestones where totalHours >= m.hours {
            let achieved = existing.contains { $0.type == .hoursReached && $0.title == m.title }
            if !achieved {
                award(
                    context: context,
                    type: .hoursReached,
                    title: m.title,
                    detail: "\(m.hours)時間のインプットを達成しました！",
                    iconName: m.icon
                )
                return
            }
        }
    }

    // MARK: - First output

    private func checkFirstOutput(context: ModelContext, existing: [Milestone]) {
        let outputDescriptor = FetchDescriptor<OutputLog>()
        let outputs = (try? context.fetch(outputDescriptor)) ?? []
        guard !outputs.isEmpty else { return }

        guard !existing.contains(where: { $0.type == .firstOutput }) else { return }

        award(
            context: context,
            type: .firstOutput,
            title: "はじめての発語！",
            detail: "お子さんの英語が花開き始めました！",
            iconName: "sparkles"
        )
    }

    // MARK: - Streak milestones

    private func checkStreakMilestones(context: ModelContext, logService: InputLogService, existing: [Milestone]) {
        let streak = logService.currentStreak()

        for sm in Milestone.streakMilestones where streak >= sm.days {
            let achieved = existing.contains { $0.type == .streak && $0.title == sm.title }
            if !achieved {
                award(
                    context: context,
                    type: .streak,
                    title: sm.title,
                    detail: "\(sm.days)日連続で記録を続けました！",
                    iconName: sm.icon
                )
                return
            }
        }
    }

    // MARK: - Helpers

    private func fetchExisting(context: ModelContext) -> [Milestone] {
        let descriptor = FetchDescriptor<Milestone>()
        return (try? context.fetch(descriptor)) ?? []
    }

    private func award(context: ModelContext, type: MilestoneType, title: String, detail: String, iconName: String) {
        let milestone = Milestone(type: type, title: title, detail: detail, iconName: iconName)
        context.insert(milestone)
        if context.saveOrReturnError() != nil {
            awardError = "保存できませんでした"
            return
        }
        newMilestone = milestone
        showToast = true
    }
}
