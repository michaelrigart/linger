import Foundation

public enum SessionInhibition {
    // Swift does not import CGSession.h's CFSTR macros, and the lock key is undocumented, so both keys are spelled out.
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
