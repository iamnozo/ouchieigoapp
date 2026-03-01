import Testing
import Foundation
@testable import OuchiEigoApp

@Suite("HomeViewModel")
struct HomeViewModelTests {

    @Test func totalMinutesWithStartingHours() {
        let vm = HomeViewModel()
        vm.appRecordedMinutes = 120
        vm.startingHours = 10
        #expect(vm.totalMinutes == 720) // 120 + 10*60
    }

    @Test func totalMinutesWithoutStartingHours() {
        let vm = HomeViewModel()
        vm.appRecordedMinutes = 90
        vm.startingHours = 0
        #expect(vm.totalMinutes == 90)
    }

    @Test func totalHoursConversion() {
        let vm = HomeViewModel()
        vm.appRecordedMinutes = 90
        vm.startingHours = 0
        #expect(vm.totalHours == 1.5)
    }

    @Test func progressFractionHalf() {
        let vm = HomeViewModel()
        vm.appRecordedMinutes = 60_000 // 1000h
        vm.startingHours = 0
        vm.goalHours = 2000
        #expect(vm.progressFraction == 0.5)
    }

    @Test func progressFractionCappedAtOne() {
        let vm = HomeViewModel()
        vm.appRecordedMinutes = 180_000 // 3000h
        vm.startingHours = 0
        vm.goalHours = 2000
        #expect(vm.progressFraction == 1.0)
    }

    @Test func progressFractionGoalZero() {
        let vm = HomeViewModel()
        vm.goalHours = 0
        #expect(vm.progressFraction == 0)
    }
}
