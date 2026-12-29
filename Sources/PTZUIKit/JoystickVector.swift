import Foundation

/// A two-axis joystick vector. X grows to the right and Y grows upward.
public struct JoystickVector: Equatable, Sendable {
    public let x: Double
    public let y: Double

    public static let zero = JoystickVector(x: 0, y: 0)

    public init(x: Double, y: Double) {
        self.x = min(max(x, -1), 1)
        self.y = min(max(y, -1), 1)
    }

    public var magnitude: Double {
        hypot(x, y)
    }

    /// Applies a radial deadzone and remaps the remaining travel to 0...1.
    public static func normalized(x: Double, y: Double, deadzone: Double = 0) -> JoystickVector {
        let raw = JoystickVector(x: x, y: y)
        let length = raw.magnitude
        let clampedDeadzone = min(max(deadzone, 0), 0.99)
        guard length > clampedDeadzone, length > 0 else { return .zero }
        let magnitude = min(1, (length - clampedDeadzone) / (1 - clampedDeadzone))
        return JoystickVector(x: raw.x / length * magnitude, y: raw.y / length * magnitude)
    }
}

/// Pure geometry for the two-axis spring joystick.
public struct JoystickGeometry: Equatable, Sendable {
    public let size: Double
    public let knobDiameterRatio: Double
    public let deadzone: Double

    public init(size: Double = 144, knobDiameterRatio: Double = 0.28, deadzone: Double = 0.08) {
        self.size = size
        self.knobDiameterRatio = min(max(knobDiameterRatio, 0.01), 0.95)
        self.deadzone = min(max(deadzone, 0), 0.99)
    }

    public var knobRadius: Double {
        size * knobDiameterRatio / 2
    }

    public var travelRadius: Double {
        max(0, size / 2 - knobRadius)
    }

    /// Clamps a finger translation to the knob travel radius.
    public func offset(x: Double, y: Double) -> (x: Double, y: Double) {
        guard travelRadius > 0 else { return (0, 0) }
        let distance = hypot(x, y)
        guard distance > travelRadius, distance > 0 else { return (x, y) }
        let scale = travelRadius / distance
        return (x * scale, y * scale)
    }

    /// Converts a finger translation into a normalized joystick vector.
    public func vector(x: Double, y: Double) -> JoystickVector {
        let clamped = offset(x: x, y: y)
        guard travelRadius > 0 else { return .zero }
        return JoystickVector.normalized(
            x: clamped.x / travelRadius,
            y: -clamped.y / travelRadius,
            deadzone: deadzone
        )
    }
}

struct JoystickGestureState: Equatable, Sendable {
    private(set) var isActive = false
    private(set) var vector: JoystickVector = .zero

    mutating func began() -> PtzControlEvent<JoystickVector> {
        isActive = true
        vector = .zero
        return PtzControlEvent(phase: .began, value: .zero)
    }

    mutating func changed(_ vector: JoystickVector) -> PtzControlEvent<JoystickVector> {
        self.vector = vector
        return PtzControlEvent(phase: .changed, value: vector)
    }

    mutating func ended() -> PtzControlEvent<JoystickVector> {
        isActive = false
        vector = .zero
        return PtzControlEvent(phase: .ended, value: .zero)
    }

    mutating func cancelled() -> PtzControlEvent<JoystickVector> {
        isActive = false
        vector = .zero
        return PtzControlEvent(phase: .cancelled, value: .zero)
    }
}
