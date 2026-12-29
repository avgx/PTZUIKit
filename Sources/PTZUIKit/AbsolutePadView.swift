#if os(iOS) || os(macOS) || os(visionOS)

import SwiftUI

/// An absolute pad that emits normalized targets without sending commands or throttling.
public struct AbsolutePadView: View {
    @Binding private var target: NormalizedPoint

    private let size: CGFloat
    private let geometry: AbsolutePadGeometry
    private let accessibilityLabel: String
    private let tint: Color
    private let trackColor: Color
    private let lineColor: Color
    private let onEvent: (PtzControlEvent<NormalizedPoint>) -> Void

    @State private var interaction = AbsolutePadGestureState()

    public init(
        target: Binding<NormalizedPoint>,
        size: CGFloat = 220,
        knobDiameter: CGFloat = 32,
        tapThreshold: Double = 4,
        accessibilityLabel: String = "Absolute pad",
        tint: Color = .accentColor,
        trackColor: Color = .secondary.opacity(0.35),
        lineColor: Color = .secondary.opacity(0.35),
        onEvent: @escaping (PtzControlEvent<NormalizedPoint>) -> Void
    ) {
        self._target = target
        self.size = size
        self.geometry = AbsolutePadGeometry(
            size: Double(size),
            knobDiameter: Double(knobDiameter),
            tapThreshold: tapThreshold
        )
        self.accessibilityLabel = accessibilityLabel
        self.tint = tint
        self.trackColor = trackColor
        self.lineColor = lineColor
        self.onEvent = onEvent
    }

    public var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(trackColor, lineWidth: 1)
                )

            Rectangle()
                .fill(lineColor)
                .frame(width: 1)

            Rectangle()
                .fill(lineColor)
                .frame(height: 1)

            Circle()
                .fill(tint.opacity(0.85))
                .frame(width: CGFloat(geometry.knobDiameter), height: CGFloat(geometry.knobDiameter))
                .offset(knobOffset)
        }
        .frame(width: size, height: size)
        .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    if !interaction.isActive {
                        emit(interaction.began(currentTarget: target))
                    }
                    let isTap = geometry.isTap(
                        startX: Double(value.startLocation.x),
                        startY: Double(value.startLocation.y),
                        endX: Double(value.location.x),
                        endY: Double(value.location.y)
                    )
                    guard !isTap else { return }
                    let point = geometry.point(
                        x: Double(value.location.x),
                        y: Double(value.location.y)
                    )
                    target = point
                    emit(interaction.moved(to: point))
                }
                .onEnded { value in
                    let isTap = geometry.isTap(
                        startX: Double(value.startLocation.x),
                        startY: Double(value.startLocation.y),
                        endX: Double(value.location.x),
                        endY: Double(value.location.y)
                    )
                    if interaction.hasMoved, !isTap {
                        let event = interaction.ended()
                        target = event.value
                        emit(event)
                    } else {
                        finishCancelled()
                    }
                }
        )
        .onDisappear {
            if interaction.isActive {
                finishCancelled()
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(accessibilityLabel))
        .accessibilityValue(Text(accessibilityValue))
    }

    private var knobOffset: CGSize {
        let location = geometry.location(for: target)
        return CGSize(
            width: CGFloat(location.x - geometry.size / 2),
            height: CGFloat(location.y - geometry.size / 2)
        )
    }

    private var accessibilityValue: String {
        String(format: "%.2f, %.2f", target.x, target.y)
    }

    var configuredAccessibilityLabel: String {
        accessibilityLabel
    }

    var hitAreaSize: CGSize {
        CGSize(width: size, height: size)
    }

    private func finishCancelled() {
        let event = interaction.cancelled()
        target = event.value
        emit(event)
    }

    private func emit(_ event: PtzControlEvent<NormalizedPoint>) {
        onEvent(event)
    }
}
#endif
