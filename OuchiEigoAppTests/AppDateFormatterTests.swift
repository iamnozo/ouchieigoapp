import Testing
import Foundation
@testable import OuchiEigoApp

@Suite("AppDateFormatter - minutesToDisplayText")
struct MinutesToDisplayTextTests {

    @Test func zeroMinutes() {
        #expect(AppDateFormatter.minutesToDisplayText(0) == "0分")
    }

    @Test func thirtyMinutes() {
        #expect(AppDateFormatter.minutesToDisplayText(30) == "30分")
    }

    @Test func exactlyOneHour() {
        #expect(AppDateFormatter.minutesToDisplayText(60) == "1時間")
    }

    @Test func oneHourThirtyMinutes() {
        #expect(AppDateFormatter.minutesToDisplayText(90) == "1時間30分")
    }

    @Test func twoHoursFiveMinutes() {
        #expect(AppDateFormatter.minutesToDisplayText(125) == "2時間5分")
    }
}

@Suite("AppDateFormatter - hoursDisplayText")
struct HoursDisplayTextTests {

    @Test func zeroMinutesDisplay() {
        #expect(AppDateFormatter.hoursDisplayText(0) == "0分")
    }

    @Test func underOneHour() {
        #expect(AppDateFormatter.hoursDisplayText(30) == "30分")
    }

    @Test func oneHour() {
        #expect(AppDateFormatter.hoursDisplayText(60) == "1.0時間")
    }

    @Test func oneAndHalfHours() {
        #expect(AppDateFormatter.hoursDisplayText(90) == "1.5時間")
    }
}

@Suite("AppDateFormatter - DateFormatters")
struct DateFormatterTests {

    @Test func dateOnlyFormat() {
        var cal = Calendar(identifier: .gregorian)
        cal.locale = Locale(identifier: "ja_JP")
        let date = cal.date(from: DateComponents(year: 2026, month: 2, day: 28))!
        let result = AppDateFormatter.dateOnly.string(from: date)
        #expect(result.contains("2月28日"))
    }

    @Test func monthYearFormat() {
        var cal = Calendar(identifier: .gregorian)
        cal.locale = Locale(identifier: "ja_JP")
        let date = cal.date(from: DateComponents(year: 2026, month: 2, day: 1))!
        let result = AppDateFormatter.monthYear.string(from: date)
        #expect(result == "2026年2月")
    }
}
