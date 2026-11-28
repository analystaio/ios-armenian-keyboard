//
//  ReviewPrompt.swift
//  ArmenianKeyboard
//
//  Asks for an App Store rating once the keyboards have proven themselves:
//  only after setup is finished, a keyboard is added, and the person has
//  opened the app on a second day. At most once per app version; iOS itself
//  further caps the prompt at three times a year and may skip it.
//
//  The keyboard extensions cannot show this prompt, so the container app does.
//

import StoreKit
import UIKit

enum ReviewPrompt {
    private static let lastDayKey = "review.lastReadyDay"
    private static let readyDaysKey = "review.readyDays"
    private static let askedVersionKey = "review.askedVersion"

    /// Distinct days the app was opened with a keyboard added before asking.
    private static let minDays = 2

    static func noteReadyVisit(isSetUp: Bool, onboardingDone: Bool) {
        guard isSetUp, onboardingDone else { return }

        let defaults = UserDefaults.standard
        let today = Calendar.current.startOfDay(for: Date())

        var days = defaults.integer(forKey: readyDaysKey)
        if (defaults.object(forKey: lastDayKey) as? Date) != today {
            days += 1
            defaults.set(days, forKey: readyDaysKey)
            defaults.set(today, forKey: lastDayKey)
        }

        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        guard days >= minDays,
              defaults.string(forKey: askedVersionKey) != version
        else { return }

        // Mark first: refresh() runs on both appear and activate at launch.
        defaults.set(version, forKey: askedVersionKey)

        // Let the home screen settle before the sheet appears.
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            guard let scene = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .first(where: { $0.activationState == .foregroundActive })
            else { return }
            SKStoreReviewController.requestReview(in: scene)
        }
    }
}
