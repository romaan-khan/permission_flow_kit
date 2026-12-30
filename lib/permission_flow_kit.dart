/// Permission flow state machine + gate widget.
library;

import 'package:flutter/material.dart';

enum PermissionStatus {
  unknown,
  granted,
  denied,
  permanentlyDenied,
  restricted,
}

enum PermissionStep {
  rationale,
  requesting,
  granted,
  deniedRetry,
  openSettings,
}

/// Implement with your platform permission plugin of choice.
abstract interface class PermissionGateway {
  Future<PermissionStatus> check(String permission);
  Future<PermissionStatus> request(String permission);
  Future<void> openSettings();
}

/// Decides the next UI step so users never hit a permission dead end.
PermissionStep stepFor(PermissionStatus status, {bool rationaleShown = false}) {
  return switch (status) {
    PermissionStatus.granted => PermissionStep.granted,
    PermissionStatus.permanentlyDenied ||
    PermissionStatus.restricted =>
      PermissionStep.openSettings,
    PermissionStatus.denied =>
      rationaleShown ? PermissionStep.deniedRetry : PermissionStep.rationale,
    PermissionStatus.unknown => PermissionStep.rationale,
  };
}

class PermissionFlowController extends ChangeNotifier {
  PermissionFlowController({required this.gateway, required this.permission});
  final PermissionGateway gateway;
  final String permission;
  PermissionStatus status = PermissionStatus.unknown;
  bool _rationaleShown = false;
  PermissionStep get step => stepFor(status, rationaleShown: _rationaleShown);

  Future<void> refresh() async {
    status = await gateway.check(permission);
    notifyListeners();
  }

  Future<void> request() async {
    _rationaleShown = true;
    status = await gateway.request(permission);
    notifyListeners();
  }

  Future<void> openSettings() => gateway.openSettings();
}

/// Shows [granted] only when permission is granted; otherwise the
/// matching recovery UI from [builder].
class PermissionGate extends StatelessWidget {
  const PermissionGate({
    super.key,
    required this.controller,
    required this.granted,
    required this.builder,
  });
  final PermissionFlowController controller;
  final Widget granted;
  final Widget Function(
    BuildContext context,
    PermissionStep step,
    PermissionFlowController c,
  ) builder;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: controller,
        builder: (context, _) => controller.step == PermissionStep.granted
            ? granted
            : builder(context, controller.step, controller),
      );
}
