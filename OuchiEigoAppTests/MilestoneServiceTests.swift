import Testing
import Foundation
import SwiftData
@testable import OuchiEigoApp

private func makeContainer() throws -> ModelContainer {
    try ModelContainer(
        for: InputLog.self, OutputLog.self, Milestone.self, ChildProfile.self, Material.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
}

private func addInputLogs(totalMinutes: Int, context: ModelContext) {
    let log = InputLog(category: .audio, durationMinutes: totalMinutes)
    context.insert(log)
    try? context.save()
}

private func addLogsForDays(_ days: Int, context: ModelContext) {
    let cal = Calendar.current
    let today = cal.startOfDay(for: Date())
    for d in 0..<days {
        let date = cal.date(byAdding: .day, value: -d, to: today)!.addingTimeInterval(3600)
        let log = InputLog(date: date, category: .audio, durationMinutes: 30)
        context.insert(log)
    }
    try? context.save()
}

@Suite("MilestoneService - Hour Milestones")
struct MilestoneServiceHourTests {

    @MainActor @Test func tenHoursAwardsBadge() throws {
        let container = try makeContainer()
        let context = container.mainContext
        addInputLogs(totalMinutes: 600, context: context) // 10 hours

        let logService = InputLogService()
        logService.reload(context: context)

        let service = MilestoneService()
        service.checkAll(context: context, logService: logService)

        #expect(service.showToast)
        #expect(service.newMilestone?.title == "はじめの一歩")
    }

    @MainActor @Test func nineHoursNoBadge() throws {
        let container = try makeContainer()
        let context = container.mainContext
        addInputLogs(totalMinutes: 540, context: context) // 9 hours

        let logService = InputLogService()
        logService.reload(context: context)

        let service = MilestoneService()
        service.checkAll(context: context, logService: logService)

        #expect(!service.showToast)
        #expect(service.newMilestone == nil)
    }

    @MainActor @Test func existingBadgeNotDuplicated() throws {
        let container = try makeContainer()
        let context = container.mainContext
        addInputLogs(totalMinutes: 600, context: context)

        let existing = Milestone(type: .hoursReached, title: "はじめの一歩", detail: "", iconName: "shoeprints.fill")
        context.insert(existing)
        try? context.save()

        let logService = InputLogService()
        logService.reload(context: context)

        let service = MilestoneService()
        service.checkAll(context: context, logService: logService)

        let milestones = try context.fetch(FetchDescriptor<Milestone>())
        let firstStepCount = milestones.filter { $0.title == "はじめの一歩" }.count
        #expect(firstStepCount == 1)
    }

    @MainActor @Test func startingHoursDoNotAffectBadges() throws {
        let container = try makeContainer()
        let context = container.mainContext

        let profile = ChildProfile(name: "test", birthDate: Date(), startingHours: 5000)
        context.insert(profile)
        try? context.save()

        let logService = InputLogService()
        logService.reload(context: context)

        let service = MilestoneService()
        service.checkAll(context: context, logService: logService)

        #expect(service.newMilestone == nil)
    }
}

@Suite("MilestoneService - First Output")
struct MilestoneServiceOutputTests {

    @MainActor @Test func noOutputNoBadge() throws {
        let container = try makeContainer()
        let context = container.mainContext

        let logService = InputLogService()
        let service = MilestoneService()
        service.checkAll(context: context, logService: logService)

        #expect(service.newMilestone == nil)
    }

    @MainActor @Test func firstOutputAwardsBadge() throws {
        let container = try makeContainer()
        let context = container.mainContext

        let output = OutputLog(date: Date(), content: "hello")
        context.insert(output)
        try? context.save()

        let logService = InputLogService()
        logService.reload(context: context)

        let service = MilestoneService()
        service.checkAll(context: context, logService: logService)

        let milestones = try context.fetch(FetchDescriptor<Milestone>())
        let firstOutputMilestones = milestones.filter { $0.type == .firstOutput }
        #expect(firstOutputMilestones.count == 1)
    }

    @MainActor @Test func firstOutputNotDuplicated() throws {
        let container = try makeContainer()
        let context = container.mainContext

        let output = OutputLog(date: Date(), content: "hello")
        context.insert(output)
        let existing = Milestone(type: .firstOutput, title: "はじめての発語！", detail: "", iconName: "sparkles")
        context.insert(existing)
        try? context.save()

        let logService = InputLogService()
        logService.reload(context: context)

        let service = MilestoneService()
        service.checkAll(context: context, logService: logService)

        let milestones = try context.fetch(FetchDescriptor<Milestone>())
        let firstOutputCount = milestones.filter { $0.type == .firstOutput }.count
        #expect(firstOutputCount == 1)
    }
}

@Suite("MilestoneService - Streak Milestones")
struct MilestoneServiceStreakTests {

    @MainActor @Test func sevenDayStreakAwardsBadge() throws {
        let container = try makeContainer()
        let context = container.mainContext
        addLogsForDays(7, context: context)

        let logService = InputLogService()
        logService.reload(context: context)

        let service = MilestoneService()
        service.checkAll(context: context, logService: logService)

        let milestones = try context.fetch(FetchDescriptor<Milestone>())
        let streakBadge = milestones.first { $0.type == .streak }
        #expect(streakBadge?.title == "1週間連続!")
    }

    @MainActor @Test func sixDayStreakNoBadge() throws {
        let container = try makeContainer()
        let context = container.mainContext
        addLogsForDays(6, context: context)

        let logService = InputLogService()
        logService.reload(context: context)

        let service = MilestoneService()
        service.checkAll(context: context, logService: logService)

        let milestones = try context.fetch(FetchDescriptor<Milestone>())
        let streakBadges = milestones.filter { $0.type == .streak }
        #expect(streakBadges.isEmpty)
    }
}
