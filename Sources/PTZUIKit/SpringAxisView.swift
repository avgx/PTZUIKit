#if os(iOS) || os(macOS) || os(visionOS)

import SwiftUI

/// A one-axis spring control that returns to center on release.
public struct SpringAxisView: View {
    private let orientation: SpringAxisOrientation
    private let length: CGFloat
    private let thickness: CGFloat
    private let title: String?
    private let iconSystemName: String?
    private let accessibilityLabel: String
    private let geometry: SpringAxisGeometry
    private let tint: Color
    private let trackColor: Color
    private let valueBinding: Binding<SpringAxisValue>?
    private let onEvent: (PtzControlEvent<SpringAxisValue>) -> Void

    @State private var interaction = SpringAxisGestureState()

    public init(
        orientation: SpringAxisOrientation = .horizontal,
        length: CGFloat = 240,
        thickness: CGFloat = 56,
        knobDiameter: CGFloat = 36,
        title: String? = nil,
        iconSystemName: String? = nil,
        accessibilityLabel: String = "Spring axis",
        deadzone: Double = 0.08,
        tint: Color = .accentColor,
        trackColor: Color = .secondary.opacity(0.35),
        value: Binding<SpringAxisValue>? = nil,
        onEvent: @escaping (PtzControlEvent<SpringAxisValue>) -> Void
    ) {
        self.orientation = orientation
        self.length = length
        self.thickness = thickness
        self.title = title
        self.iconSystemName = iconSystemName
        self.accessibilityLabel = accessibilityLabel
        self.geometry = SpringAxisGeometry(
            length: Double(length),
            knobDiameter: Double(knobDiameter),
            deadzone: deadzone,
            orientation: orientation
        )
        self.tint = tint
        self.trackColor = trackColor
        self.valueBinding = value
        self.onEvent = onEvent
    }

    public var body: some View {
        VStack(spacing: 8) {
            if title != nil || iconSystemName != nil {
                HStack(spacing: 6) {
                    if let iconSystemName {
                        Image(systemName: iconSystemName)
                    }
                    if let title {
                        Text(title)
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            track
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(accessibilityLabel))
        .accessibilityValue(Text(accessibilityValue))
    }

    private var track: some View {
        ZStack {
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay(Capsule().stroke(trackColor, lineWidth: 1))

            if orientation == .horizontal {
                Rectangle()
                    .fill(trackColor)
                    .frame(width: 1, height: thickness - 18)
            } else {
                Rectangle()
                    .fill(trackColor)
                    .frame(width: thickness - 18, height: 1)
            }

            Circle()
                .fill(tint.opacity(0.85))
                .frame(width: CGFloat(geometry.knobDiameter), height: CGFloat(geometry.knobDiameter))
                .offset(knobOffset)
        }
        .frame(
            width: orientation == .horizontal ? length : thickness,
            height: orientation == .horizontal ? thickness : length
        )
        .contentShape(Capsule())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    if !interaction.isActive {
                        emit(interaction.began())
                    }
                    let axisValue = geometry.value(
                        x: Double(value.translation.width),
                        y: Double(value.translation.height)
                    )
                    valueBinding?.wrappedValue = axisValue
                    emit(interaction.changed(axisValue))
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
    }

    private var displayedValue: SpringAxisValue {
        valueBinding?.wrappedValue ?? interaction.value
    }

    private var knobOffset: CGSize {
        let displacement = displayedValue.value * geometry.travelRadius
        let offset = geometry.offset(for: displacement)
        return CGSize(width: CGFloat(offset.x), height: CGFloat(offset.y))
    }

    private var accessibilityValue: String {
        String(format: "%.2f", displayedValue.value)
    }

    var configuredAccessibilityLabel: String {
        accessibilityLabel
    }

    var hitAreaSize: CGSize {
        orientation == .horizontal
            ? CGSize(width: length, height: thickness)
            : CGSize(width: thickness, height: length)
    }

    private func finish(phase: PtzControlPhase) {
        let event = phase == .cancelled ? interaction.cancelled() : interaction.ended()
        valueBinding?.wrappedValue = .zero
        emit(event)
    }

    private func emit(_ event: PtzControlEvent<SpringAxisValue>) {
        onEvent(event)
    }
}
#endif
