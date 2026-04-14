//
//  ClickyAnalytics.swift
//  leanring-buddy
//
//  Analytics stub — all methods are no-ops in BeatBuddy.
//  The original Clicky implementation used PostHog; that dependency
//  has been removed since BeatBuddy is a focused FL Studio companion.
//

import Foundation

enum ClickyAnalytics {
    static func configure() {}
    static func trackAppOpened() {}
    static func trackPushToTalkPressed() {}
    static func trackPushToTalkReleased() {}
    static func trackUserMessageSent(transcript: String) {}
    static func trackElementPointed(elementLabel: String?) {}
    static func trackOnboardingStarted() {}
    static func trackOnboardingReplayed() {}
    static func identify(userId: String) {}
}
