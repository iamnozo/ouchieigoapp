import Foundation
import SwiftData
import UIKit

@MainActor
@Observable
final class TimerViewModel {
    var isRunning = false
    var elapsedSeconds: Int = 0
    var selectedCategory: InputCategory = .audio
    var materialName: String = ""
    var errorMessage: String?

    private var tickTask: Task<Void, Never>?
    private var bgObserver: (any NSObjectProtocol)?
    private var fgObserver: (any NSObjectProtocol)?

    private static let defaults = UserDefaults.standard
    private enum Keys {
        static let isRunning = "timer_isRunning"
        static let startDate = "timer_startDate"
        static let accumulatedSeconds = "timer_accumulatedSeconds"
        static let category = "timer_category"
        static let materialName = "timer_materialName"
    }

    var elapsedMinutes: Int {
        elapsedSeconds / 60
    }

    var displayTime: String {
        let hours = elapsedSeconds / 3600
        let minutes = (elapsedSeconds % 3600) / 60
        let seconds = elapsedSeconds % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }

    // MARK: - Lifecycle

    init() {
        restoreState()
    }

    // MARK: - Controls

    func start() {
        guard !isRunning else { return }
        isRunning = true
        persistState()
        startTicking()
        observeAppLifecycle()
    }

    func pause() {
        isRunning = false
        tickTask?.cancel()
        tickTask = nil
        persistState()
    }

    func stop() {
        pause()
        removeLifecycleObservers()
    }

    func reset() {
        stop()
        elapsedSeconds = 0
        clearPersistedState()
    }

    func saveLog(context: ModelContext) {
        guard elapsedMinutes > 0 else { return }
        let log = InputLog(
            category: selectedCategory,
            durationMinutes: elapsedMinutes,
            materialName: materialName.isEmpty ? nil : materialName
        )
        context.insert(log)
        if context.saveOrReturnError() != nil {
            errorMessage = "保存できませんでした"
            return
        }
        reset()
    }

    // MARK: - AsyncStream tick

    private func startTicking() {
        tickTask?.cancel()
        tickTask = Task { [weak self] in
            for await _ in Self.secondTicks() {
                guard let self, !Task.isCancelled else { return }
                self.elapsedSeconds += 1
            }
        }
    }

    private static func secondTicks() -> AsyncStream<Void> {
        AsyncStream { continuation in
            let source = DispatchSource.makeTimerSource(queue: .main)
            source.schedule(deadline: .now() + 1, repeating: 1.0)
            source.setEventHandler { continuation.yield() }
            source.setCancelHandler { continuation.finish() }
            continuation.onTermination = { _ in source.cancel() }
            source.resume()
        }
    }

    // MARK: - Background / Foreground

    private func observeAppLifecycle() {
        removeLifecycleObservers()

        bgObserver = NotificationCenter.default.addObserver(
            forName: UIApplication.didEnterBackgroundNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.handleBackground()
            }
        }

        fgObserver = NotificationCenter.default.addObserver(
            forName: UIApplication.willEnterForegroundNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.handleForeground()
            }
        }
    }

    private func removeLifecycleObservers() {
        if let bgObserver { NotificationCenter.default.removeObserver(bgObserver) }
        if let fgObserver { NotificationCenter.default.removeObserver(fgObserver) }
        bgObserver = nil
        fgObserver = nil
    }

    private func handleBackground() {
        tickTask?.cancel()
        tickTask = nil
        persistState()
    }

    private func handleForeground() {
        guard isRunning else { return }
        let accumulated = Self.defaults.integer(forKey: Keys.accumulatedSeconds)
        if let startDate = Self.defaults.object(forKey: Keys.startDate) as? Date {
            let bgElapsed = Int(Date().timeIntervalSince(startDate))
            elapsedSeconds = accumulated + max(bgElapsed, 0)
        }
        persistState()
        startTicking()
    }

    // MARK: - UserDefaults persistence

    private func persistState() {
        Self.defaults.set(isRunning, forKey: Keys.isRunning)
        Self.defaults.set(elapsedSeconds, forKey: Keys.accumulatedSeconds)
        Self.defaults.set(Date(), forKey: Keys.startDate)
        Self.defaults.set(selectedCategory.rawValue, forKey: Keys.category)
        Self.defaults.set(materialName, forKey: Keys.materialName)
    }

    private func restoreState() {
        let wasRunning = Self.defaults.bool(forKey: Keys.isRunning)
        let accumulated = Self.defaults.integer(forKey: Keys.accumulatedSeconds)

        if let catRaw = Self.defaults.string(forKey: Keys.category),
           let cat = InputCategory(rawValue: catRaw) {
            selectedCategory = cat
        }
        materialName = Self.defaults.string(forKey: Keys.materialName) ?? ""

        guard wasRunning, accumulated > 0 else {
            elapsedSeconds = accumulated
            return
        }

        if let startDate = Self.defaults.object(forKey: Keys.startDate) as? Date {
            let bgElapsed = Int(Date().timeIntervalSince(startDate))
            elapsedSeconds = accumulated + max(bgElapsed, 0)
        } else {
            elapsedSeconds = accumulated
        }

        isRunning = true
        persistState()
        startTicking()
        observeAppLifecycle()
    }

    private func clearPersistedState() {
        Self.defaults.removeObject(forKey: Keys.isRunning)
        Self.defaults.removeObject(forKey: Keys.startDate)
        Self.defaults.removeObject(forKey: Keys.accumulatedSeconds)
        Self.defaults.removeObject(forKey: Keys.category)
        Self.defaults.removeObject(forKey: Keys.materialName)
    }
}
