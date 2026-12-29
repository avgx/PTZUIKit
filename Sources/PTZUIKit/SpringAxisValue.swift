import Foundation

/// A one-axis spring value in -1...1.
public struct SpringAxisValue: Equatable, Sendable {
    public let value: Double

    public static let zero = SpringAxisValue(0)

    public init(_ value: Double) {
        self.value = min(max(value, -1), 1)
    }

    public var magnitude: Double {
        abs(value)
    }

    /// Applies a deadzone and remaps the remaining travel to 0...1.
    public static func normalized(displacement: Double, travel: Double, deadzone: Double = 0) -> SpringAxisValue {
        let clampedDeadzone = min(max(deadzone, 0), 0.99)
        let deadzoneTravel = clampedDeadzone * travel
        guard travel > 0, abs(displacement) > deadzoneTravel else { return .zero }
        let usableTravel = travel - deadzoneTravel
        guard usableTravel > 0 else { return .zero }
        let magnitude = min(1, max(0, (abs(displacement) - deadzoneTravel) / usableTravel))
        return SpringAxisValue(displacement < 0 ? -magnitude : magnitude)
    }
}

public enum SpringAxisOrientation: Equatable, Sendable {
    case horizontal
    case vertical
}

/// Pure geometry for a one-axis spring control.
public struct SpringAxisGeometry: Equatable, Sendable {
    public let length: Double
    public let knobDiameter: Double
    public let deadzone: Double
    public let orientation: SpringAxisOrientation

    public init(
        length: Double = 240,
        knobDiameter: Double = 36,
        deadzone: Double = 0.08,
        orientation: SpringAxisOrientation = .horizontal
    ) {
        self.length = length
        self.knobDiameter = knobDiameter
        self.deadzone = min(max(deadzone, 0), 0.99)
        self.orientation = orientation
    }

    public var knobRadius: Double {
        knobDiameter / 2
    }

    public var travelRadius: Double {
        max(0, length / 2 - knobRadius)
    }

    /// Converts a finger translation to a signed displacement along the axis.
    /// Horizontal: right is positive. Vertical: up is positive.
    public func displacement(x: Double, y: Double) -> Double {
        orientation == .horizontal ? x : -y
    }

    public func clampedDisplacement(x: Double, y: Double) -> Double {
        let value = displacement(x: x, y: y)
        return min(max(value, -travelRadius), travelRadius)
    }

    /// Converts a clamped displacement back to a knob-center offset.
    public func offset(for displacement: Double) -> (x: Double, y: Double) {
        let clamped = min(max(displacement, -travelRadius), travelRadius)
        return orientation == .horizontal ? (clamped, 0) : (0, -clamped)
    }

    public func value(x: Double, y: Double) -> SpringAxisValue {
        guard travelRadius > 0 else { return .zero }
        return SpringAxisValue.normalized(
            displacement: clampedDisplacement(x: x, y: y),
            travel: travelRadius,
            deadzone: deadzone
        )
    }
}

struct SpringAxisGestureState: Equatable, Sendable {
    private(set) var isActive = false
    private(set) var value: SpringAxisValue = .zero

    mutating func began() -> PtzControlEvent<SpringAxisValue> {
        isActive = true
        value = .zero
        return PtzControlEvent(phase: .began, value: .zero)
    }

    mutating func changed(_ value: SpringAxisValue) -> PtzControlEvent<SpringAxisValue> {
        self.value = value
        return PtzControlEvent(phase: .changed, value: value)
    }

    mutating func ended() -> PtzControlEvent<SpringAxisValue> {
        isActive = false
        value = .zero
        return PtzControlEvent(phase: .ended, value: .zero)
    }

    mutating func cancelled() -> PtzControlEvent<SpringAxisValue> {
        isActive = false
        value = .zero
        return PtzControlEvent(phase: .cancelled, value: .zero)
    }
}
