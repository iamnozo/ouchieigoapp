import Testing
import Foundation
@testable import OuchiEigoApp

@Suite("TimerViewModel")
struct TimerViewModelTests {

    // MARK: - displayTime

    @MainActor @Test func displayTimeZero() {
        let vm = TimerViewModel()
        vm.reset()
        #expect(vm.displayTime == "00:00:00")
    }

    @MainActor @Test func displayTime65Seconds() {
        let vm = TimerViewModel()
        vm.reset()
        vm.elapsedSeconds = 65
        #expect(vm.displayTime == "00:01:05")
    }

    @MainActor @Test func displayTime1h1m1s() {
        let vm = TimerViewModel()
        vm.reset()
        vm.elapsedSeconds = 3661
        #expect(vm.displayTime == "01:01:01")
    }

    @MainActor @Test func displayTimeMaxDay() {
        let vm = TimerViewModel()
        vm.reset()
        vm.elapsedSeconds = 86399
        #expect(vm.displayTime == "23:59:59")
    }

    // MARK: - elapsedMinutes

    @MainActor @Test func elapsedMinutesBelowOne() {
        let vm = TimerViewModel()
        vm.reset()
        vm.elapsedSeconds = 59
        #expect(vm.elapsedMinutes == 0)
    }

    @MainActor @Test func elapsedMinutesExactlyOne() {
        let vm = TimerViewModel()
        vm.reset()
        vm.elapsedSeconds = 60
        #expect(vm.elapsedMinutes == 1)
    }

    @MainActor @Test func elapsedMinutesTruncates() {
        let vm = TimerViewModel()
        vm.reset()
        vm.elapsedSeconds = 125
        #expect(vm.elapsedMinutes == 2)
    }

    // MARK: - State transitions

    @MainActor @Test func startSetsRunning() {
        let vm = TimerViewModel()
        vm.reset()
        vm.start()
        #expect(vm.isRunning)
        vm.reset()
    }

    @MainActor @Test func doubleStartIsSafe() {
        let vm = TimerViewModel()
        vm.reset()
        vm.start()
        vm.start()
        #expect(vm.isRunning)
        vm.reset()
    }

    @MainActor @Test func pauseStopsRunning() {
        let vm = TimerViewModel()
        vm.reset()
        vm.start()
        vm.pause()
        #expect(!vm.isRunning)
        vm.reset()
    }

    @MainActor @Test func resetClearsAll() {
        let vm = TimerViewModel()
        vm.elapsedSeconds = 500
        vm.start()
        vm.reset()
        #expect(vm.elapsedSeconds == 0)
        #expect(!vm.isRunning)
    }

    // MARK: - saveLog guard

    @MainActor @Test func saveLogGuardUnderOneMinute() {
        let vm = TimerViewModel()
        vm.reset()
        vm.elapsedSeconds = 59
        let container = try! SwiftData.ModelContainer(
            for: InputLog.self, ChildProfile.self, Material.self, OutputLog.self, Milestone.self,
            configurations: SwiftData.ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let context = container.mainContext
        vm.saveLog(context: context)
        let logs = try! context.fetch(SwiftData.FetchDescriptor<InputLog>())
        #expect(logs.isEmpty)
    }

    @MainActor @Test func saveLogCreatesLogAtOneMinute() {
        let vm = TimerViewModel()
        vm.reset()
        vm.elapsedSeconds = 60
        vm.selectedCategory = .audio
        let container = try! SwiftData.ModelContainer(
            for: InputLog.self, ChildProfile.self, Material.self, OutputLog.self, Milestone.self,
            configurations: SwiftData.ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let context = container.mainContext
        vm.saveLog(context: context)
        let logs = try! context.fetch(SwiftData.FetchDescriptor<InputLog>())
        #expect(logs.count == 1)
        #expect(logs.first?.durationMinutes == 1)
        #expect(vm.elapsedSeconds == 0)
    }
}

import SwiftData
