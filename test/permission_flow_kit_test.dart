import 'package:flutter_test/flutter_test.dart';
import 'package:permission_flow_kit/permission_flow_kit.dart';

void main() {
  test('steps never dead-end', () {
    expect(stepFor(PermissionStatus.granted), PermissionStep.granted);
    expect(
      stepFor(PermissionStatus.permanentlyDenied),
      PermissionStep.openSettings,
    );
    expect(stepFor(PermissionStatus.denied), PermissionStep.rationale);
    expect(
      stepFor(PermissionStatus.denied, rationaleShown: true),
      PermissionStep.deniedRetry,
    );
  });
}
