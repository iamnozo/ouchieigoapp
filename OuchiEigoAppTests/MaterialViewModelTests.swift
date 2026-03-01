import Testing
import Foundation
@testable import OuchiEigoApp

@Suite("MaterialViewModel")
struct MaterialViewModelTests {

    @Test func emptyNameIsInvalid() {
        let vm = MaterialViewModel()
        vm.name = ""
        #expect(!vm.isValid)
    }

    @Test func whitespaceOnlyIsInvalid() {
        let vm = MaterialViewModel()
        vm.name = "   "
        #expect(!vm.isValid)
    }

    @Test func validName() {
        let vm = MaterialViewModel()
        vm.name = "Peppa Pig"
        #expect(vm.isValid)
    }
}
