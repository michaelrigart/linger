import Foundation
import Testing
@testable import LingerCore

private let morning = utc("2026-10-30T07:12:00Z")
private let evening = utc("2026-10-30T16:48:50Z")

private func status(_ s: EngineStatus, _ locale: Locale = enGB) -> String {
    PanelCopy.statusLine(s, locale: locale, timeZone: tz)
}

private func hint(
    _ next: (target: Appearance, at: Date)?,
    isDue: Bool = false,
    auto: Bool = true,
    stepAside: Bool = true
) -> String? {
    PanelCopy.switchLine(next, isDue: isDue, appearanceIsAuto: auto, stepAsideEnabled: stepAside, locale: enGB, timeZone: tz)
}

@Test func statusLines() {
    #expect(PanelCopy.clock(morning, locale: enGB, timeZone: tz) == "08:12")
    #expect(PanelCopy.clock(morning, locale: enUS, timeZone: tz) == "8:12\u{202F}AM")
    #expect(PanelCopy.clock(evening, locale: enGB, timeZone: tz) == "17:49")
    #expect(status(.active(since: morning)).contains("08:12"))
    #expect(status(.active(since: morning), enUS).contains("8:12\u{202F}AM"))
    #expect(status(.paused(until: utc("2026-10-30T14:30:00Z"))).contains("15:30"))
    #expect(status(.steppingAside(target: .dark)).contains("Dark"))
    #expect(status(.steppingAside(target: .light)).contains("Light"))
    let each: [EngineStatus] = [.active(since: morning), .paused(until: morning), .off, .steppingAside(target: .dark), .needsPermission]
    #expect(Set(each.map { status($0) }).count == each.count)

    #expect(PanelCopy.title(.active(since: morning)) == PanelCopy.title(.steppingAside(target: .dark)))
    #expect(PanelCopy.title(.off) == PanelCopy.title(.needsPermission))
    #expect(Set([PanelCopy.title(.active(since: morning)), PanelCopy.title(.paused(until: morning)), PanelCopy.title(.off)]).count == 3)
}

@Test func switchLine() throws {
    let ahead = try #require(hint((.dark, evening)))
    #expect(ahead.contains("Dark") && ahead.contains("17:49"))
    let autoHint = try #require(hint(nil, auto: false))
    #expect(autoHint.contains("Auto"))
    #expect(hint((.dark, evening), auto: false) == autoHint)
    #expect(hint(nil) == nil)
    #expect(hint((.dark, .now), isDue: true, stepAside: false) == nil)
    #expect(hint(nil, auto: false, stepAside: false) == nil)
}

@Test func switchLineWhenDue() throws {
    let at = utc("2026-10-30T16:50:00Z")
    let dark = try #require(hint((.dark, at), isDue: true))
    let light = try #require(hint((.light, at), isDue: true))
    #expect(dark.contains("Dark") && light.contains("Light"))
    #expect(!dark.contains("17:50"))
}

@Test func locationAndIcons() {
    #expect(PanelCopy.locationLine(identifier: "Europe/Brussels", coordinates: brussels).contains("Europe/Brussels"))
    #expect(!PanelCopy.locationLine(identifier: "Europe/Brussels", coordinates: nil).contains("Europe/Brussels"))
    #expect(PanelCopy.menuBarImage(.active(since: .now)) == "LingerMenuBar")
    #expect(PanelCopy.menuBarImage(.steppingAside(target: .light)) == "LingerMenuBarHalf")
    for s in [EngineStatus.off, .needsPermission, .paused(until: .now)] { #expect(PanelCopy.menuBarImage(s) == "LingerMenuBarOutline") }
}
