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

private func makeOutput(date: Date = Date(), content: String = "hello") -> OutputLog {
    OutputLog(date: date, content: content)
}

@Suite("LogViewModel - Filtering")
struct LogViewModelFilterTests {

    @Test func noFilterReturnsAll() {
        let vm = LogViewModel()
        vm.selectedCategory = nil
        let logs = [makeLog(category: .screen), makeLog(category: .audio), makeLog(category: .book)]
        #expect(vm.filteredInputLogs(logs).count == 3)
    }

    @Test func categoryFilterApplied() {
        let vm = LogViewModel()
        vm.selectedCategory = .screen
        let logs = [makeLog(category: .screen), makeLog(category: .audio), makeLog(category: .screen)]
        #expect(vm.filteredInputLogs(logs).count == 2)
    }

    @Test func resultsSortedByDateDescending() {
        let vm = LogViewModel()
        vm.selectedCategory = nil
        let older = makeLog(date: Date().addingTimeInterval(-3600))
        let newer = makeLog(date: Date())
        let result = vm.filteredInputLogs([older, newer])
        #expect(result.first?.date == newer.date)
    }
}

@Suite("LogViewModel - Grouping")
struct LogViewModelGroupTests {

    @Test func sameDateGroupedTogether() {
        let vm = LogViewModel()
        vm.selectedCategory = nil
        let now = Date()
        let logs = [makeLog(date: now), makeLog(date: now)]
        let groups = vm.groupedByDate(logs)
        #expect(groups.count == 1)
        #expect(groups.first?.logs.count == 2)
    }

    @Test func differentDatesCreateMultipleGroups() {
        let vm = LogViewModel()
        vm.selectedCategory = nil
        let today = Date()
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!
        let twoDaysAgo = Calendar.current.date(byAdding: .day, value: -2, to: today)!
        let logs = [makeLog(date: today), makeLog(date: yesterday), makeLog(date: twoDaysAgo)]
        let groups = vm.groupedByDate(logs)
        #expect(groups.count == 3)
    }

    @Test func groupsOrderedNewestFirst() {
        let vm = LogViewModel()
        vm.selectedCategory = nil
        let today = Date()
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!
        let logs = [makeLog(date: yesterday), makeLog(date: today)]
        let groups = vm.groupedByDate(logs)
        #expect(groups.first?.logs.first?.date == today)
    }

    @Test func outputsGroupedByDate() {
        let vm = LogViewModel()
        let today = Date()
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!
        let outputs = [makeOutput(date: today), makeOutput(date: yesterday)]
        let groups = vm.groupedOutputsByDate(outputs)
        #expect(groups.count == 2)
    }
}
