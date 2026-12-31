# permission_flow_kit

[![pub package](https://img.shields.io/pub/v/permission_flow_kit.svg)](https://pub.dev/packages/permission_flow_kit) [![pub points](https://img.shields.io/pub/points/permission_flow_kit)](https://pub.dev/packages/permission_flow_kit/score) [![likes](https://img.shields.io/pub/likes/permission_flow_kit)](https://pub.dev/packages/permission_flow_kit)

**Permission flows with no dead ends.**

## Why

Camera permission denied once → your feature is broken forever. Denied permanently → only Settings can fix it, but most apps show the same useless dialog. Permission UX is a state machine, so model it as one.

## Features

- Explicit states: rationale → requesting → granted / denied-retry / open-settings
- Permanent-denial and restricted states route to Settings recovery
- `PermissionGate` widget shows your feature only when granted
- Bring your own platform plugin via a 3-method gateway interface
- `stepFor` pure function — every transition is unit-testable
- Zero dependencies beyond Flutter

## Installation

```yaml
dependencies:
  permission_flow_kit: ^0.1.1
```

```bash
flutter pub add permission_flow_kit
```

## Usage

```dart
import 'package:flutter/material.dart';
import 'package:permission_flow_kit/permission_flow_kit.dart';

// Adapt your permission plugin of choice:
class CameraGateway implements PermissionGateway {
  @override Future<PermissionStatus> check(String p) async => /* plugin */ PermissionStatus.unknown;
  @override Future<PermissionStatus> request(String p) async => /* plugin */ PermissionStatus.granted;
  @override Future<void> openSettings() async { /* plugin */ }
}

final controller = PermissionFlowController(
  gateway: CameraGateway(),
  permission: 'camera',
)..refresh();

PermissionGate(
  controller: controller,
  granted: const CameraView(),
  builder: (context, step, c) => switch (step) {
    PermissionStep.rationale => RationaleView(onContinue: c.request),
    PermissionStep.deniedRetry => RetryView(onRetry: c.request),
    PermissionStep.openSettings => SettingsView(onOpen: c.openSettings),
    _ => const SizedBox.shrink(),
  },
)
```

## API

| API | Description |
| --- | --- |
| `PermissionFlowController` | `gateway`, `permission`; `status`, `step`, `refresh()`, `request()`, `openSettings()` (ChangeNotifier) |
| `PermissionGate` | `controller`, `granted` widget, `builder(context, step, controller)` |
| `PermissionGateway` | Interface: `check`, `request`, `openSettings` |
| `stepFor(status)` | Maps status (+ rationale shown) to the next UI step |
| `PermissionStatus / PermissionStep` | Enums for platform state and UI state |

## How it works

Platform permission state and UI step are separate enums, connected by one pure `stepFor` function. The controller is a plain `ChangeNotifier`, so it works with Provider, Riverpod, BLoC or setState. No plugin is bundled — you keep full control of platform permissions and store declarations.

## Example

See [`example/example.dart`](example/example.dart) for a runnable minimal example.

## Contributing

Issues and pull requests are welcome on [GitHub](https://github.com/romaan-khan/permission_flow_kit).

## License

MIT © Romaan Ahmad Khan
