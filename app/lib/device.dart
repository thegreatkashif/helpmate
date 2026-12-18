import 'dart:io';

import 'package:flutter/services.dart';

import 'doctor.dart';

Future<DeviceProfile> readDevice() async {
  final data = (await const MethodChannel('helpmate/device')
      .invokeMapMethod<String, dynamic>('profile'))!;
  return (
    ramGB: (data['ram'] as int) / 1e9,
    freeGB: (data['free'] as int) / 1e9,
    abi: data['abi'] as String,
    cores: Platform.numberOfProcessors,
    platform: Platform.operatingSystem,
  );
}
