import Testing
import Foundation
@testable import OuchiEigoApp

private func makeLog(
    date: Date = Date(),
    category: InputCategory = .audio,
    minutes: Int = 30
) -> InputLog {
    InputLog(date: date, category: category, durationMinutes: minutes)
}

private func cal() -> Calendar { Calendar.current }
private func today() -> Date { cal().startOfDay(for: Date()) }
private func daysAgo(_ n: Int) -> Date {
    cal().date(byAdding: .day, value: -n, to: today())!
}

private func service(with logs: [InputLog]) -> InputLogService {
    let s = InputLogService()
    s.setLogsForTesting(logs)
    return s
}

// MARK: - Totals

@Suite("InputLogService - Totals")
struct InputLogServiceTotalsTests {

    @Test func totalMinutesEmpty() {
        #expect(service(with: []).totalMinutes == 0)
    }

    @Test func totalMinutesSum() {
        let s = service(with: [makeLog(minutes: 10), makeLog(minutes: 20), makeLog(minutes: 30)])
        #expect(s.totalMinutes == 60)
    }

    @Test func totalHoursConversion() {
        #expect(service(with: [makeLog(minutes: 120)]).totalHours == 2.0)
    }
}

// MARK: - Date-range filtering

@Suite("InputLogService - Date Filtering")
struct InputLogServiceDateFilterTests {

    @Test func todayLogOnly() {
        let s = service(with: [
            makeLog(date: today().addingTimeInterval(3600), minutes: 30),
            makeLog(date: daysAgo(1).addingTimeInterval(3600), minutes: 60),
        ])
        #expect(s.minutes(from: today()) == 30)
    }

    @Test func excludesYesterday() {
        let s = service(with: [makeLog(date: daysAgo(1).addingTimeInterval(100), minutes: 45)])
        #expect(s.minutes(from: today()) == 0)
    }

    @Test func startDateBoundaryInclusive() {
        let start = today()
        let s = service(with: [makeLog(date: start, minutes: 15)])
        #expect(s.minutes(from: start) == 15)
    }

    @Test func endDateBoundaryExclusive() {
        let end = today()
        let s = service(with: [makeLog(date: end, minutes: 15)])
        #expect(s.minutes(from: daysAgo(1), to: end) == 0)
    }

    @Test func logsCount() {
        let s = service(with: [
            makeLog(date: today().addingTimeInterval(100), minutes: 10),
            makeLog(date: today().addingTimeInterval(200), minutes: 20),
            makeLog(date: daysAgo(2).addingTimeInterval(100), minutes: 30),
        ])
        #expect(s.logs(from: today()).count == 2)
    }
}

// MARK: - Category breakdown

@Suite("InputLogService - Category Breakdown")
struct InputLogServiceCategoryTests {

    @Test func threeCategoriesCorrectTotals() {
        let s = service(with: [
            makeLog(date: today(), category: .screen, minutes: 10),
            makeLog(date: today(), category: .audio, minutes: 20),
            makeLog(date: today(), category: .book, minutes: 30),
        ])
        let r = s.minutesByCategory(from: daysAgo(1))
        #expect(r[.screen] == 10)
        #expect(r[.audio] == 20)
        #expect(r[.book] == 30)
    }

    @Test func sameCategoryMerged() {
        let s = service(with: [
            makeLog(date: today(), category: .screen, minutes: 10),
            makeLog(date: today(), category: .screen, minutes: 25),
        ])
        #expect(s.minutesByCategory(from: daysAgo(1))[.screen] == 35)
    }

    @Test func excludesOutOfRange() {
        let s = service(with: [makeLog(date: daysAgo(5), category: .audio, minutes: 60)])
        #expect(s.minutesByCategory(from: today()).isEmpty)
    }

    @Test func emptyLogsReturnsEmptyDict() {
        #expect(service(with: []).minutesByCategory(from: daysAgo(1)).isEmpty)
    }
}

// MARK: - Streak

@Suite("InputLogService - Streak")
struct InputLogServiceStreakTests {

    @Test func noLogsStreakZero() {
        #expect(service(with: []).currentStreak() == 0)
    }

    @Test func todayOnlyStreakOne() {
        let s = service(with: [makeLog(date: today().addingTimeInterval(3600))])
        #expect(s.currentStreak() == 1)
    }

    @Test func threeDayStreak() {
        let s = service(with: [
            makeLog(date: today().addingTimeInterval(100)),
            makeLog(date: daysAgo(1).addingTimeInterval(100)),
            makeLog(date: daysAgo(2).addingTimeInterval(100)),
        ])
        #expect(s.currentStreak() == 3)
    }

    @Test func todayMissingYesterdayStreak() {
        let s = service(with: [
            makeLog(date: daysAgo(1).addingTimeInterval(100)),
            makeLog(date: daysAgo(2).addingTimeInterval(100)),
            makeLog(date: daysAgo(3).addingTimeInterval(100)),
        ])
        #expect(s.currentStreak() == 3)
    }

    @Test func gapBreaksStreak() {
        let s = service(with: [
            makeLog(date: today().addingTimeInterval(100)),
            makeLog(date: daysAgo(1).addingTimeInterval(100)),
            makeLog(date: daysAgo(3).addingTimeInterval(100)),
        ])
        #expect(s.currentStreak() == 2)
    }
}
