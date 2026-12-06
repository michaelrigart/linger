import Foundation

public enum SessionInhibition {
    // Swift does not import the CFSTR macros in CGSession.h, so the keys are spelled out.
    private static let onConsoleKey = "kCGSSessionOnConsoleKey"
    private static let screenIsLockedKey = "CGSSessionScreenIsLocked"

    public static func isInhibited(
        sessionDictionary: [String: Any],
        screenLockedByNotification: Bool,
        asleep: Bool
    ) -> Bool {
        asleep || screenLockedByNotification || isInhibited(sessionDictionary: sessionDictionary)
    }

    static func isInhibited(sessionDictionary: [String: Any]) -> Bool {
        let onConsole = sessionDictionary[onConsoleKey] as? Bool ?? false
        let locked = sessionDictionary[screenIsLockedKey] as? Bool ?? false
        return !onConsole || locked
    }
}
