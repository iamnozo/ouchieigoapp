import Testing
import Foundation
@testable import OuchiEigoApp

@Suite("Milestone - Static Data Integrity")
struct MilestoneStaticDataTests {

    @Test func hourMilestonesSortedAscending() {
        let hours = Milestone.hourMilestones.map(\.hours)
        #expect(hours == hours.sorted())
    }

    @Test func hourMilestonesNoDuplicateHours() {
        let hours = Milestone.hourMilestones.map(\.hours)
        #expect(Set(hours).count == hours.count)
    }

    @Test func hourMilestonesAllHaveContent() {
        for m in Milestone.hourMilestones {
            #expect(!m.title.isEmpty)
            #expect(!m.icon.isEmpty)
        }
    }

    @Test func hourMilestonesCount() {
        #expect(Milestone.hourMilestones.count == 12)
    }

    @Test func streakMilestonesSortedAndComplete() {
        let days = Milestone.streakMilestones.map(\.days)
        #expect(days == days.sorted())
        #expect(Milestone.streakMilestones.count == 3)
        for sm in Milestone.streakMilestones {
            #expect(!sm.title.isEmpty)
            #expect(!sm.icon.isEmpty)
        }
    }
}
