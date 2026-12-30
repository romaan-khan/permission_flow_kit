import 'package:flutter/material.dart';
import 'package:permission_flow_kit/permission_flow_kit.dart';

void main() {
  final step = stepFor(PermissionStatus.denied);
  runApp(MaterialApp(
      home: Scaffold(body: Center(child: Text('Next step: ${step.name}')))));
}
