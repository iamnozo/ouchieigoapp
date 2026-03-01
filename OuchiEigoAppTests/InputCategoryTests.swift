import Testing
import Foundation
@testable import OuchiEigoApp

@Suite("InputCategory")
struct InputCategoryTests {

    @Test func allCasesCount() {
        #expect(InputCategory.allCases.count == 6)
    }

    @Test func displayNamesNotEmpty() {
        for cat in InputCategory.allCases {
            #expect(!cat.displayName.isEmpty)
        }
    }

    @Test func iconNamesNotEmpty() {
        for cat in InputCategory.allCases {
            #expect(!cat.iconName.isEmpty)
        }
    }

    @Test func isScreenTimeClassification() {
        #expect(InputCategory.screen.isScreenTime == true)
        #expect(InputCategory.app.isScreenTime == true)
        #expect(InputCategory.audio.isScreenTime == false)
        #expect(InputCategory.book.isScreenTime == false)
        #expect(InputCategory.talk.isScreenTime == false)
        #expect(InputCategory.other.isScreenTime == false)
    }
}
