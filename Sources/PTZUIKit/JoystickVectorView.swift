#if os(iOS) || os(macOS) || os(visionOS)

import SwiftUI

/// A two-axis spring joystick that returns to center on release.
public struct JoystickVectorView: View {
    private let size: CGFloat
    private let geometry: JoystickGeometry
    private let accessibilityLabel: String
    private let tint: Color
    private let trackColor: Color
    private let lineColor: Color
    private let onEvent: ((PtzControlEvent<JoystickVector>) -> Void)?
    private let onVectorChanged: (JoystickVector) -> Void

    @State private var dragOffset: CGSize = .zero
    @State private var interaction = JoystickGestureState()

    /// Preserves the original API: trailing closure receives the normalized vector.
    public init(
        size: CGFloat = 144,
        knobDiameterRatio: CGFloat = 0.28,
        deadzone: Double = 0.08,
        accessibilityLabel: String = "PTZ joystick",
        tint: Color = .accentColor,
        trackColor: Color = .secondary.opacity(0.35),
        lineColor: Color = .secondary.opacity(0.35),
        onEvent: ((PtzControlEvent<JoystickVector>) -> Void)? = nil,
        onVectorChanged: @escaping (JoystickVector) -> Void
    ) {
        self.size = size
        self.geometry = JoystickGeometry(
            size: Double(size),
            knobDiameterRatio: Double(knobDiameterRatio),
            deadzone: deadzone
        )
        self.accessibilityLabel = accessibilityLabel
        self.tint = tint
        self.trackColor = trackColor
        self.lineColor = lineColor
        self.onEvent = onEvent
        self.onVectorChanged = onVectorChanged
    }

    public var body: some View {
        ZStack {
            Circle()
                .fill(.ultraThinMaterial)
                .overlay(Circle().stroke(trackColor, lineWidth: 1))

            Rectangle()
                .fill(lineColor)
                .frame(width: 1)
                .padding(.vertical, 14)

            Rectangle()
                .fill(lineColor)
                .frame(height: 1)
                .padding(.horizontal, 14)

            Circle()
                .fill(tint.opacity(0.85))
                .frame(
                    width: size * CGFloat(geometry.knobDiameterRatio),
                    height: size * CGFloat(geometry.knobDiameterRatio)
                )
                .offset(dragOffset)
        }
        .frame(width: size, height: size)
        .contentShape(Circle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    if !interaction.isActive {
                        emit(interaction.began())
                    }
                    let offset = geometry.offset(
                        x: Double(value.translation.width),
                        y: Double(value.translation.height)
                    )
                    dragOffset = CGSize(width: CGFloat(offset.x), height: CGFloat(offset.y))
                    let vector = geometry.vector(
                        x: Double(value.translation.width),
                        y: Double(value.translation.height)
                    )
                    onVectorChanged(vector)
                    emit(interaction.changed(vector))
                }
                .onEnded { _ in
                    finish(phase: .ended)
                }
        )
        .onDisappear {
            if interaction.isActive {
                finish(phase: .cancelled)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(accessibilityLabel))
        .accessibilityValue(Text(accessibilityValue))
    }

    private var accessibilityValue: String {
        String(format: "%.2f, %.2f", interaction.vector.x, interaction.vector.y)
    }

    var configuredAccessibilityLabel: String {
        accessibilityLabel
    }

    var hitAreaSize: CGSize {
        CGSize(width: size, height: size)
    }

    private func finish(phase: PtzControlPhase) {
        let event = phase == .cancelled ? interaction.cancelled() : interaction.ended()
        withAnimation(.easeOut(duration: 0.18)) {
            dragOffset = .zero
        }
        onVectorChanged(.zero)
        emit(event)
    }

    private func emit(_ event: PtzControlEvent<JoystickVector>) {
        onEvent?(event)
    }
}
#endif
