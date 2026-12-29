import 'package:flutter/services.dart';

/// Controls the platform keep-screen-on flag while a session is running.
class KeepScreenOnService {
  const KeepScreenOnService();

  static const String channelName = 'com.example.focus/keep_screen_on';
  static const MethodChannel _channel = MethodChannel(channelName);

  /// Returns true when the platform accepted the flag change and false when
  /// the platform has no implementation or rejected it.
  Future<bool> setEnabled(bool enabled) async {
    try {
      await _channel.invokeMethod<void>('setKeepScreenOn', enabled);
      return true;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
