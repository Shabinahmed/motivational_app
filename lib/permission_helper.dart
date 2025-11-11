import 'package:flutter/services.dart';

class PermissionHelper {
  static const platform = MethodChannel('exact_alarm_permission_channel');

  /// Check aur agar zarurat ho to settings page open karo
  static Future<void> ensureExactAlarmPermission() async {
    try {
      final bool granted =
      await platform.invokeMethod('checkExactAlarmPermission');
      if (!granted) {
        await platform.invokeMethod('requestExactAlarmPermission');
      }
    } on PlatformException catch (e) {
      print("Error checking exact alarm permission: $e");
    }
  }
}
