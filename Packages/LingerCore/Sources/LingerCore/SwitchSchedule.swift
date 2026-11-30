import Foundation

public enum SwitchSchedule {
    public static let darkThreshold = -5.0
    public static let lightThreshold = -1.0

    public static func dueSwitch(
        at date: Date,
        coordinates: Coordinates,
        timeZone: TimeZone,
        effective: Appearance
    ) -> Appearance? {
        guard reachesBothThresholds(on: date, coordinates: coordinates, timeZone: timeZone) else { return nil }
        let altitude = SolarCalculator.altitude(at: date, coordinates: coordinates)
        let expected: Appearance
        if altitude >= lightThreshold {
            expected = .light
        } else if altitude <= darkThreshold {
            expected = .dark
        } else {
            return nil
        }
        return expected == effective ? nil : expected
    }

    public static func nextStepAside(
        after date: Date,
        coordinates: Coordinates,
        timeZone: TimeZone,
        effective: Appearance
    ) -> (target: Appearance, at: Date)? {
        if let due = dueSwitch(at: date, coordinates: coordinates, timeZone: timeZone, effective: effective) {
            return (due, date)
        }
        let target: Appearance = effective == .light ? .dark : .light
        let crossing = effective == .light
            ? SolarCalculator.nextCrossing(of: darkThreshold, rising: false, after: date, coordinates: coordinates)
            : SolarCalculator.nextCrossing(of: lightThreshold, rising: true, after: date, coordinates: coordinates)
        guard let crossing,
              reachesBothThresholds(on: crossing, coordinates: coordinates, timeZone: timeZone)
        else { return nil }
        return (target, crossing)
    }

    /// Keeps the time of a step-aside that stays due, where `nextStepAside` would report the current time on every call.
    public static func settled(
        _ next: (target: Appearance, at: Date)?,
        replacing current: (target: Appearance, at: Date)?,
        at now: Date
    ) -> (target: Appearance, at: Date)? {
        guard let next, let current, next.target == current.target, next.at <= now, current.at <= now
        else { return next }
        return current
    }

    private static func reachesBothThresholds(on date: Date, coordinates: Coordinates, timeZone: TimeZone) -> Bool {
        let range = SolarCalculator.altitudeRange(onDayContaining: date, timeZone: timeZone, coordinates: coordinates)
        return range.upperBound >= lightThreshold && range.lowerBound <= darkThreshold
    }
}
