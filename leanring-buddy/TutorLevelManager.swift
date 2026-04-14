//
//  TutorLevelManager.swift
//  leanring-buddy
//
//  Tracks the user's position within an FL Studio learning level.
//  Manages step timing, hint tier escalation, and observation counts.
//  Builds the context block that gets injected into the FL Studio
//  tutor system prompt so Claude knows what step to teach next.
//

import Combine
import Foundation

@MainActor
final class TutorLevelManager: ObservableObject {
    /// The level currently being taught, or nil if no level is active.
    @Published private(set) var activeLevel: FLStudioLevel?

    /// 0-based index of the step the user is currently on.
    @Published private(set) var currentStepIndex: Int = 0

    /// True while a level is in progress (started and not yet completed).
    @Published private(set) var isActive: Bool = false

    /// True once the user has completed all steps in the active level.
    @Published private(set) var isLevelComplete: Bool = false

    /// When the user moved onto the current step.
    private var stepStartTime: Date = Date()

    /// How many tutor observations have fired on the current step.
    /// Resets to zero each time the step advances.
    private(set) var observationCountOnCurrentStep: Int = 0

    // MARK: - Derived State

    var currentStep: FLStudioStep? {
        guard let level = activeLevel,
              currentStepIndex < level.steps.count else { return nil }
        return level.steps[currentStepIndex]
    }

    var timeOnCurrentStep: TimeInterval {
        Date().timeIntervalSince(stepStartTime)
    }

    /// Hint tier based on how long the user has been on the current step.
    /// Tier 0 = no hint, tier 1 = nudge, tier 2 = specific, tier 3 = full walkthrough.
    var currentHintTier: Int {
        guard let step = currentStep, !step.hints.isEmpty else { return 0 }
        let elapsed = timeOnCurrentStep
        // Walk hints in reverse to find the highest tier whose threshold is met
        for (index, hint) in step.hints.enumerated().reversed() {
            if elapsed >= hint.minimumSecondsOnStep {
                return index + 1
            }
        }
        return 0
    }

    var isOnFinalStep: Bool {
        guard let level = activeLevel else { return false }
        return currentStepIndex >= level.steps.count - 1
    }

    /// Human-readable progress string for the panel UI.
    var progressSummary: String {
        guard let level = activeLevel, let step = currentStep else { return "" }
        return "Step \(currentStepIndex + 1) of \(level.steps.count) — \(step.title)"
    }

    /// 0.0–1.0 progress fraction for the progress bar.
    var progressFraction: Double {
        guard let level = activeLevel, level.steps.count > 0 else { return 0 }
        return Double(currentStepIndex) / Double(level.steps.count)
    }

    // MARK: - Level Lifecycle

    func startLevel(_ level: FLStudioLevel) {
        activeLevel = level
        currentStepIndex = 0
        isActive = true
        isLevelComplete = false
        stepStartTime = Date()
        observationCountOnCurrentStep = 0
        print("📚 TutorLevelManager: started Level \(level.number) — \(level.title)")
    }

    /// Goes back one step. Resets timing and observation count so the
    /// step intro fires fresh on the next observation.
    func goToPreviousStep() {
        guard currentStepIndex > 0 else { return }
        currentStepIndex -= 1
        stepStartTime = Date()
        observationCountOnCurrentStep = 0
        isLevelComplete = false
        isActive = true
        print("📚 TutorLevelManager: went back to step \(currentStepIndex + 1) — \(currentStep?.title ?? "")")
    }

    /// Called by CompanionManager when the student clicks Done.
    func advanceToNextStep() {
        guard let level = activeLevel else { return }

        if currentStepIndex < level.steps.count - 1 {
            currentStepIndex += 1
            stepStartTime = Date()
            observationCountOnCurrentStep = 0
            print("📚 TutorLevelManager: advanced to step \(currentStepIndex + 1) — \(currentStep?.title ?? "")")
        } else {
            completeLevel()
        }
    }

    /// Called by CompanionManager when Claude signals the final step is done.
    func completeLevel() {
        isActive = false
        isLevelComplete = true
        print("📚 TutorLevelManager: Level \(activeLevel?.number ?? 0) complete!")
    }

    /// Called before each tutor observation so the hint tier calculation
    /// in the system prompt reflects the number of observations already made.
    func recordObservationStarting() {
        observationCountOnCurrentStep += 1
    }

    // MARK: - System Prompt Context Builder

    /// Builds the context block injected into the FL Studio tutor system prompt.
    /// Each observation call this to give Claude accurate step + timing info.
    func buildSystemPromptContext() -> String {
        guard let level = activeLevel, let step = currentStep else { return "" }

        let completedStepsText: String = {
            guard currentStepIndex > 0 else { return "none yet" }
            return level.steps.prefix(currentStepIndex)
                .map { "✓ Step \($0.index + 1): \($0.title)" }
                .joined(separator: "\n")
        }()

        let upcomingStepsText: String = {
            let upcoming = level.steps.dropFirst(currentStepIndex + 1).prefix(3)
            guard !upcoming.isEmpty else { return "none — this is the final step" }
            return upcoming
                .map { "  Step \($0.index + 1): \($0.title)" }
                .joined(separator: "\n")
        }()

        let hintTier = currentHintTier
        let activeHintText: String = {
            guard hintTier > 0 && !step.hints.isEmpty else {
                return "no hint — user just started this step or is moving fast"
            }
            let hintIndex = min(hintTier - 1, step.hints.count - 1)
            let hint = step.hints[hintIndex]
            let pointingNote = hint.shouldAggressivelyPoint
                ? " (use [POINT] aggressively for this hint)"
                : ""
            return hint.text + pointingNote
        }()

        return """
        ─── FL STUDIO LEVEL CONTEXT ───
        LEVEL: \(level.number) — \(level.title) by \(level.artist)
        CURRENT STEP: \(currentStepIndex + 1) of \(level.steps.count) — \(step.title)
        TIME ON THIS STEP: \(Int(timeOnCurrentStep)) seconds
        HINT TIER: \(hintTier) (0=no hints, 1=nudge, 2=specific, 3=full walkthrough with pointing)
        OBSERVATION COUNT ON THIS STEP: \(observationCountOnCurrentStep)

        STEP INTRO TEXT — deliver this verbatim on the first observation of each step (observationCount == 1):
        \(step.introText)

        COMPLETION CRITERIA — what to look for in the screenshot to confirm the step is done:
        \(step.completionCriteria)

        ACTIVE HINT (use only if step is not done AND hint tier > 0):
        \(activeHintText)

        COMPLETED STEPS:
        \(completedStepsText)

        COMING UP:
        \(upcomingStepsText)
        ─── END LEVEL CONTEXT ───
        """
    }
}
