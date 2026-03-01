import Testing
import Foundation
@testable import OuchiEigoApp

@Suite("InputLog - resolvedName")
struct InputLogResolvedNameTests {

    @Test func materialNameTakesPriority() {
        let log = InputLog(category: .screen, durationMinutes: 30, materialName: "Peppa")
        #expect(log.resolvedName == "Peppa")
    }

    @Test func fallsBackToMaterialObject() {
        let material = Material(name: "SSS", category: .audio, iconName: "music.note")
        let log = InputLog(category: .audio, durationMinutes: 30, material: material)
        #expect(log.resolvedName == "SSS")
    }

    @Test func fallsBackToCategoryDisplayName() {
        let log = InputLog(category: .audio, durationMinutes: 30)
        #expect(log.resolvedName == "かけ流し")
    }

    @Test func materialNameOverridesMaterialObject() {
        let material = Material(name: "SSS", category: .audio, iconName: "music.note")
        let log = InputLog(category: .audio, durationMinutes: 30, materialName: "Peppa", material: material)
        #expect(log.resolvedName == "Peppa")
    }
}
