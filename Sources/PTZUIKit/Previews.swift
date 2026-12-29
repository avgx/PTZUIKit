#if DEBUG && (os(iOS) || os(macOS) || os(visionOS))

import SwiftUI

private struct JoystickPreview: View {
    @State private var vector = JoystickVector.zero

    var body: some View {
        VStack(spacing: 12) {
            JoystickVectorView(accessibilityLabel: "PTZ joystick") { vector = $0 }
            Text(String(format: "%.2f, %.2f", vector.x, vector.y))
                .monospacedDigit()
        }
        .padding()
    }
}

private struct SpringAxisPreview: View {
    @State private var value = SpringAxisValue.zero

    var body: some View {
        VStack(spacing: 16) {
            SpringAxisView(
                orientation: .horizontal,
                title: "Zoom",
                iconSystemName: "plus.magnifyingglass",
                accessibilityLabel: "Zoom axis"
            ) { value = $0.value }
            SpringAxisView(
                orientation: .vertical,
                title: "Focus",
                iconSystemName: "camera.aperture",
                accessibilityLabel: "Focus axis"
            ) { value = $0.value }
            Text(String(format: "%.2f", value.value))
                .monospacedDigit()
        }
        .padding()
    }
}

private struct AbsolutePadPreview: View {
    @State private var target = NormalizedPoint.center

    var body: some View {
        VStack(spacing: 12) {
            AbsolutePadView(target: $target) { _ in }
            Text(String(format: "%.2f, %.2f", target.x, target.y))
                .monospacedDigit()
        }
        .padding()
    }
}

#Preview("Joystick") {
    JoystickPreview()
}

#Preview("Spring axes") {
    SpringAxisPreview()
}

#Preview("Absolute pad") {
    AbsolutePadPreview()
}
#endif
