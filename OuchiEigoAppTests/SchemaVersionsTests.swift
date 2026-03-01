import Testing
import Foundation
import SwiftData
@testable import OuchiEigoApp

@Suite("SchemaVersions")
struct SchemaVersionsTests {

    @Test func v1HasFiveModels() {
        #expect(SchemaV1.models.count == 5)
    }

    @Test func v2HasFiveModels() {
        #expect(SchemaV2.models.count == 5)
    }

    @Test func v1BeforeV2() {
        #expect(SchemaV1.versionIdentifier < SchemaV2.versionIdentifier)
    }

    @Test func migrationPlanHasBothSchemas() {
        #expect(AppMigrationPlan.schemas.count == 2)
    }

    @MainActor @Test func containerCreatesSuccessfully() throws {
        let schema = Schema(versionedSchema: SchemaV2.self)
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(
            for: schema,
            migrationPlan: AppMigrationPlan.self,
            configurations: [config]
        )
        let context = container.mainContext
        let profile = ChildProfile(name: "test", birthDate: Date(), startingHours: 500)
        context.insert(profile)
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<ChildProfile>())
        #expect(fetched.first?.startingHours == 500)
    }
}
