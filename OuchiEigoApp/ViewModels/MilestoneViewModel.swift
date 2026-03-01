import Foundation
import SwiftData

/// Coordinates InputLogService + MilestoneService and holds
/// toast state for ContentView's milestone overlay.
@Observable
final class MilestoneViewModel {
    let milestoneService = MilestoneService()

    var newMilestone: Milestone? {
        get { milestoneService.newMilestone }
        set { milestoneService.newMilestone = newValue }
    }

    var showMilestoneToast: Bool {
        get { milestoneService.showToast }
        set { milestoneService.showToast = newValue }
    }

    var awardError: String? {
        get { milestoneService.awardError }
        set { milestoneService.awardError = newValue }
    }

    func checkMilestones(context: ModelContext, logService: InputLogService) {
        logService.reload(context: context)
        milestoneService.checkAll(context: context, logService: logService)
    }
}
