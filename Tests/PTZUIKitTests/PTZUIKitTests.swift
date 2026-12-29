import Testing
@testable import PTZUIKit

@Suite("Joystick")
struct JoystickTests {
    @Test("Vector clamps and keeps axis signs")
    func vectorClampsAndSigns() {
        let vector = JoystickVector(x: 2, y: -3)
        #expect(vector == JoystickVector(x: 1, y: -1))
        #expect(JoystickVector.zero == JoystickVector(x: 0, y: 0))
    }

    @Test("Vector applies radial deadzone and remaps travel")
    func vectorDeadzone() {
        #expect(JoystickVector.normalized(x: 0.05, y: 0, deadzone: 0.1) == .zero)
        let vector = JoystickVector.normalized(x: 0.55, y: 0, deadzone: 0.1)
        #expect(abs(vector.x - 0.5) < 0.0001)
        #expect(abs(vector.y) < 0.0001)
    }

    @Test("Geometry accounts for knob radius and travel")
    func geometryKnobTravel() {
        let geometry = JoystickGeometry(size: 144, knobDiameterRatio: 0.28, deadzone: 0)
        #expect(abs(geometry.knobRadius - 20.16) < 0.0001)
        #expect(abs(geometry.travelRadius - 51.84) < 0.0001)
        let offset = geometry.offset(x: 500, y: 0)
        #expect(abs(offset.x - geometry.travelRadius) < 0.0001)
        #expect(abs(offset.y) < 0.0001)
        let vector = geometry.vector(x: geometry.travelRadius, y: 0)
        #expect(abs(vector.x - 1) < 0.0001)
    }

    @Test("Geometry keeps upward Y positive and diagonal magnitude")
    func geometryAxesAndDiagonals() {
        let geometry = JoystickGeometry(size: 144, deadzone: 0)
        let up = geometry.vector(x: 0, y: -geometry.travelRadius)
        #expect(abs(up.y - 1) < 0.0001)
        let diagonal = geometry.vector(x: geometry.travelRadius, y: -geometry.travelRadius)
        #expect(abs(diagonal.magnitude - 1) < 0.0001)
        #expect(diagonal.x > 0)
        #expect(diagonal.y > 0)
    }

    @Test("Gesture emits begin, change, end and cancel events")
    func gestureSequence() {
        var state = JoystickGestureState()
        #expect(state.began() == PtzControlEvent(phase: .began, value: .zero))
        let vector = JoystickVector(x: 0.5, y: 0.25)
        #expect(state.changed(vector) == PtzControlEvent(phase: .changed, value: vector))
        #expect(state.ended() == PtzControlEvent(phase: .ended, value: .zero))
        #expect(!state.isActive)

        #expect(state.began().phase == .began)
        #expect(state.cancelled() == PtzControlEvent(phase: .cancelled, value: .zero))
        #expect(!state.isActive)
    }
}

@Suite("Spring axis")
struct SpringAxisTests {
    @Test("Axis values clamp and apply deadzone")
    func axisValues() {
        #expect(SpringAxisValue(2) == SpringAxisValue(1))
        #expect(SpringAxisValue(-2) == SpringAxisValue(-1))
        #expect(SpringAxisValue.normalized(displacement: 0, travel: 100, deadzone: 0.1) == .zero)
        #expect(SpringAxisValue.normalized(displacement: 5, travel: 100, deadzone: 0.1) == .zero)
        #expect(SpringAxisValue.normalized(displacement: -5, travel: 100, deadzone: 0.1) == .zero)
        let justOutside = SpringAxisValue.normalized(displacement: 11, travel: 100, deadzone: 0.1)
        #expect(justOutside.value > 0)
        #expect(abs(justOutside.value - 1.0 / 90.0) < 0.0001)
        let value = SpringAxisValue.normalized(displacement: 55, travel: 100, deadzone: 0.1)
        #expect(abs(value.value - 0.5) < 0.0001)
    }

    @Test("Geometry signs and knob-radius travel")
    func geometry() {
        let horizontal = SpringAxisGeometry(length: 240, knobDiameter: 36, deadzone: 0, orientation: .horizontal)
        #expect(abs(horizontal.knobRadius - 18) < 0.0001)
        #expect(abs(horizontal.travelRadius - 102) < 0.0001)
        #expect(abs(horizontal.value(x: 102, y: 0).value - 1) < 0.0001)
        #expect(horizontal.value(x: -102, y: 0).value == -1)
        #expect(horizontal.clampedDisplacement(x: 500, y: 0) == horizontal.travelRadius)

        let vertical = SpringAxisGeometry(length: 240, knobDiameter: 36, deadzone: 0, orientation: .vertical)
        #expect(abs(vertical.value(x: 0, y: -102).value - 1) < 0.0001)
        #expect(vertical.value(x: 0, y: 102).value == -1)
        #expect(vertical.offset(for: 50) == (0, -50))
    }

    @Test("Gesture emits begin, change, end and cancel events")
    func gestureSequence() {
        var state = SpringAxisGestureState()
        #expect(state.began() == PtzControlEvent(phase: .began, value: .zero))
        #expect(state.changed(SpringAxisValue(0.5)) == PtzControlEvent(phase: .changed, value: SpringAxisValue(0.5)))
        #expect(state.ended() == PtzControlEvent(phase: .ended, value: .zero))
        #expect(state.began().phase == .began)
        #expect(state.cancelled() == PtzControlEvent(phase: .cancelled, value: .zero))
    }
}

@Suite("Absolute pad")
struct AbsolutePadTests {
    @Test("Point clamps to the normalized frame")
    func normalizedPoint() {
        #expect(NormalizedPoint(x: -1, y: 2) == NormalizedPoint(x: 0, y: 1))
        #expect(NormalizedPoint.center == NormalizedPoint(x: 0.5, y: 0.5))
    }

    @Test("Geometry maps between locations and normalized targets")
    func geometryMapping() {
        let geometry = AbsolutePadGeometry(size: 220, knobDiameter: 32, tapThreshold: 4)
        #expect(abs(geometry.knobRadius - 16) < 0.0001)
        #expect(abs(geometry.usableLength - 188) < 0.0001)
        #expect(geometry.point(x: 16, y: 16) == NormalizedPoint(x: 0, y: 0))
        #expect(geometry.point(x: 204, y: 204) == NormalizedPoint(x: 1, y: 1))
        let point = NormalizedPoint(x: 0.25, y: 0.75)
        let location = geometry.location(for: point)
        let roundTrip = geometry.point(x: location.x, y: location.y)
        #expect(abs(roundTrip.x - point.x) < 0.0001)
        #expect(abs(roundTrip.y - point.y) < 0.0001)
    }

    @Test("Tap threshold separates taps from drags")
    func tapThreshold() {
        let geometry = AbsolutePadGeometry(tapThreshold: 4)
        #expect(geometry.isTap(startX: 10, startY: 10, endX: 12, endY: 11))
        #expect(!geometry.isTap(startX: 10, startY: 10, endX: 20, endY: 10))
    }

    @Test("Gesture emits begin, change, end and cancel events")
    func gestureSequence() {
        var state = AbsolutePadGestureState()
        let start = NormalizedPoint(x: 0.25, y: 0.25)
        let moved = NormalizedPoint(x: 0.75, y: 0.75)
        #expect(state.began(currentTarget: start) == PtzControlEvent(phase: .began, value: start))
        #expect(state.moved(to: moved) == PtzControlEvent(phase: .changed, value: moved))
        #expect(state.ended() == PtzControlEvent(phase: .ended, value: moved))

        #expect(state.began(currentTarget: start).phase == .began)
        #expect(state.moved(to: moved).phase == .changed)
        #expect(state.cancelled() == PtzControlEvent(phase: .cancelled, value: start))
        #expect(state.target == start)
    }
}

@Suite("Accessibility and hit areas")
@MainActor
struct AccessibilityTests {
    @Test("Controls expose configurable VoiceOver names")
    func voiceOverNames() {
        let joystick = JoystickVectorView(
            accessibilityLabel: "Camera joystick"
        ) { _ in }
        #expect(joystick.configuredAccessibilityLabel == "Camera joystick")

        let axis = SpringAxisView(
            accessibilityLabel: "Camera zoom"
        ) { _ in }
        #expect(axis.configuredAccessibilityLabel == "Camera zoom")

        let pad = AbsolutePadView(
            target: .constant(.center),
            accessibilityLabel: "Camera absolute target"
        ) { _ in }
        #expect(pad.configuredAccessibilityLabel == "Camera absolute target")
    }

    @Test("Controls keep sufficient hit areas")
    func hitAreas() {
        let joystick = JoystickVectorView { _ in }
        #expect(joystick.hitAreaSize.width >= 44)
        #expect(joystick.hitAreaSize.height >= 44)

        let horizontalAxis = SpringAxisView(orientation: .horizontal) { _ in }
        #expect(horizontalAxis.hitAreaSize.width >= 44)
        #expect(horizontalAxis.hitAreaSize.height >= 44)

        let verticalAxis = SpringAxisView(orientation: .vertical) { _ in }
        #expect(verticalAxis.hitAreaSize.width >= 44)
        #expect(verticalAxis.hitAreaSize.height >= 44)

        let pad = AbsolutePadView(target: .constant(.center)) { _ in }
        #expect(pad.hitAreaSize.width >= 44)
        #expect(pad.hitAreaSize.height >= 44)
    }
}
