import Testing
import Foundation
import SwiftData
@testable import OuchiEigoApp

@Suite("ChildProfile")
struct ChildProfileTests {

    @Test func ageDisplaySixMonths() {
        let sixMonthsAgo = Calendar.current.date(byAdding: .month, value: -6, to: Date())!
        let text = ChildProfile.ageDisplayText(for: sixMonthsAgo)
        #expect(text == "6ヶ月")
    }

    @Test func ageDisplayTwoYearsThreeMonths() {
        let date = Calendar.current.date(byAdding: .month, value: -27, to: Date())!
        let text = ChildProfile.ageDisplayText(for: date)
        #expect(text == "2歳3ヶ月")
    }

    @Test func ageDisplayZeroMonths() {
        let text = ChildProfile.ageDisplayText(for: Date())
        #expect(text == "0ヶ月")
    }

    @MainActor @Test func createWithDefaultsMakesProfileAndMaterials() throws {
        let container = try ModelContainer(
            for: ChildProfile.self, Material.self, InputLog.self, OutputLog.self, Milestone.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let context = container.mainContext

        ChildProfile.createWithDefaults(
            name: "  たろう  ",
            birthDate: Date(),
            goalHours: 2000,
            startingHours: 100,
            context: context
        )

        let profiles = try context.fetch(FetchDescriptor<ChildProfile>())
        #expect(profiles.count == 1)
        #expect(profiles.first?.name == "たろう")
        #expect(profiles.first?.startingHours == 100)

        let materials = try context.fetch(FetchDescriptor<Material>())
        #expect(materials.count == 4)
    }

    @Test func defaultStartingHoursIsZero() {
        let profile = ChildProfile(name: "test", birthDate: Date())
        #expect(profile.startingHours == 0)
    }
}
