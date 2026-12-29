# PTZUIKit

SwiftUI controls for CCTV PTZ.

## Controls

- `JoystickVectorView` — two-axis spring joystick. X grows to the right and Y grows upward. Release returns to center and emits `.zero`.
- `SpringAxisView` — one-axis spring control. Horizontal right and vertical up are positive. Release returns to center and emits `.zero`. An optional `value` binding exposes or sets the current normalized `SpringAxisValue`.
- `AbsolutePadView` — absolute pad with normalized `NormalizedPoint` targets (`x` right, `y` down, both in `0...1`). It emits begin/change/end/cancel events and does not send commands or throttle.

All controls emit `PtzControlEvent` values with `began`, `changed`, `ended`, and `cancelled` phases. Labels, icons, VoiceOver names, and appearance are supplied by the host app; the package contains no product strings, networking, session logic, or server requests.

`JoystickVectorView` keeps the original trailing-closure API:

```swift
JoystickVectorView { vector in
    // normalized x/y in -1...1
}
```

New callers can observe the full event sequence:

```swift
JoystickVectorView(
    accessibilityLabel: "PTZ joystick",
    onEvent: { event in
        // event.phase: .began, .changed, .ended, .cancelled
        // event.value: JoystickVector
    }
) { vector in
    // existing vector callback
}
```

## Development

```sh
swift test
```

Open `Package.swift` in Xcode to see previews for all controls.
