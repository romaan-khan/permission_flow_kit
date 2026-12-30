# permission_flow_kit

A permission flow state machine for Flutter: rationale, request, permanent-denial detection, and open-settings recovery without dead ends.

## Install

```yaml
dependencies:
  permission_flow_kit: ^0.1.0
```

## Usage

```dart
PermissionGate(controller: controller, granted: CameraView(), builder: (ctx, step, c) => RationaleView(step: step, onRequest: c.request, onSettings: c.openSettings))
```

## License

MIT © Romaan Ahmad Khan
