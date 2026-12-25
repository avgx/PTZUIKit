import Foundation

/// A normalized target point. X grows to the right and Y grows downward.
public struct NormalizedPoint: Equatable, Sendable {
    public let x: Double
    public let y: Double

    public static let center = NormalizedPoint(x: 0.5, y: 0.5)

    public init(x: Double, y: Double) {
        self.x = min(max(x, 0), 1)
        self.y = min(max(y, 0), 1)
    }
}

/// Pure geometry for the absolute pad.
public struct AbsolutePadGeometry: Equatable, Sendable {
    public let size: Double
    public let knobDiameter: Double
    public let tapThreshold: Double

    public init(size: Double = 220, knobDiameter: Double = 32, tapThreshold: Double = 4) {
        self.size = size
        self.knobDiameter = knobDiameter
        self.tapThreshold = max(0, tapThreshold)
    }

    public var knobRadius: Double {
        knobDiameter / 2
    }

    public var usableLength: Double {
        max(0, size - knobDiameter)
    }

    /// Converts a location inside the pad into a normalized target.
    public func point(x: Double, y: Double) -> NormalizedPoint {
        guard usableLength > 0 else { return .center }
        return NormalizedPoint(
            x: (x - knobRadius) / usableLength,
            y: (y - knobRadius) / usableLength
        )
    }

    /// Converts a normalized target into a knob-center location inside the pad.
    public func location(for point: NormalizedPoint) -> (x: Double, y: Double) {
        (knobRadius + point.x * usableLength, knobRadius + point.y * usableLength)
    }

    public func isTap(startX: Double, startY: Double, endX: Double, endY: Double) -> Bool {
        hypot(endX - startX, endY - startY) < tapThreshold
    }
}

struct AbsolutePadGestureState: Equatable, Sendable {
    private(set) var isActive = false
    private(set) var initialTarget: NormalizedPoint = .center
    private(set) var target: NormalizedPoint = .center
    private(set) var hasMoved = false

    mutating func began(currentTarget: NormalizedPoint) -> PtzControlEvent<NormalizedPoint> {
        isActive = true
        initialTarget = currentTarget
        target = currentTarget
        hasMoved = false
        return PtzControlEvent(phase: .began, value: currentTarget)
    }

    mutating func moved(to target: NormalizedPoint) -> PtzControlEvent<NormalizedPoint> {
        hasMoved = true
        self.target = target
        return PtzControlEvent(phase: .changed, value: target)
    }

    mutating func ended() -> PtzControlEvent<NormalizedPoint> {
        isActive = false
        let event = PtzControlEvent(phase: .ended, value: target)
        hasMoved = false
        return event
    }

    mutating func cancelled() -> PtzControlEvent<NormalizedPoint> {
        isActive = false
        hasMoved = false
        target = initialTarget
        return PtzControlEvent(phase: .cancelled, value: initialTarget)
    }
}
