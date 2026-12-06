import Foundation
import Testing
@testable import LingerCore

private struct SessionCase: CustomTestStringConvertible, Sendable {
    let name: String
    var onConsole: Bool? = true
    var locked: Bool? = nil
    var lockedByNotification = false
    var asleep = false
    let inhibited: Bool
    var testDescription: String { name }

    // The keys are spelled as CGSession.h defines them; a typo on either side fails these cases.
    var sessionDictionary: [String: Any] {
        var d: [String: Any] = [:]
        if let onConsole { d["kCGSSessionOnConsoleKey"] = NSNumber(value: onConsole) }
        if let locked { d["CGSSessionScreenIsLocked"] = NSNumber(value: locked) }
        return d
    }
}

private let sessionCases: [SessionCase] = [
    SessionCase(name: "on console, no lock key", inhibited: false),
    SessionCase(name: "on console, unlocked", locked: false, inhibited: false),
    SessionCase(name: "locked", locked: true, inhibited: true),
    SessionCase(name: "off console", onConsole: false, inhibited: true),
    SessionCase(name: "missing console key", onConsole: nil, inhibited: true),
    SessionCase(name: "locked by notification", lockedByNotification: true, inhibited: true),
    SessionCase(name: "asleep", asleep: true, inhibited: true),
]

@Test(arguments: sessionCases)
private func sessionInhibition(_ c: SessionCase) {
    #expect(SessionInhibition.isInhibited(
        sessionDictionary: c.sessionDictionary,
        screenLockedByNotification: c.lockedByNotification,
        asleep: c.asleep
    ) == c.inhibited)
}
