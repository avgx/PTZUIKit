import Foundation

/// The phase of a continuous PTZ control interaction.
public enum PtzControlPhase: Equatable, Sendable {
    case began
    case changed
    case ended
    case cancelled
}

/// A normalized control event emitted by a PTZ control.
public struct PtzControlEvent<Value: Equatable & Sendable>: Equatable, Sendable {
    public let phase: PtzControlPhase
    public let value: Value

    public init(phase: PtzControlPhase, value: Value) {
        self.phase = phase
        self.value = value
    }
}
