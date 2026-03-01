import Testing
import Foundation
@testable import OuchiEigoApp

@Suite("ReportViewModel")
struct ReportViewModelTests {

    @Test func totalMinutesCombined() {
        let vm = ReportViewModel()
        vm.appRecordedMinutes = 120
        vm.startingHours = 5
        #expect(vm.totalMinutes == 420) // 120 + 5*60
    }

    @Test func previousMonthCrossesYear() {
        let vm = ReportViewModel()
        let jan = Calendar.current.date(from: DateComponents(year: 2026, month: 1, day: 15))!
        vm.currentMonth = jan
        vm.previousMonth()
        let month = Calendar.current.component(.month, from: vm.currentMonth)
        #expect(month == 12)
    }

    @Test func nextMonth() {
        let vm = ReportViewModel()
        let nov = Calendar.current.date(from: DateComponents(year: 2025, month: 11, day: 15))!
        vm.currentMonth = nov
        vm.nextMonth()
        let month = Calendar.current.component(.month, from: vm.currentMonth)
        #expect(month == 12)
    }

    @Test func canGoNextCurrentMonthIsFalse() {
        let vm = ReportViewModel()
        vm.currentMonth = Date()
        #expect(!vm.canGoNext)
    }

    @Test func canGoNextPastMonthIsTrue() {
        let vm = ReportViewModel()
        vm.currentMonth = Calendar.current.date(byAdding: .month, value: -2, to: Date())!
        #expect(vm.canGoNext)
    }
}
