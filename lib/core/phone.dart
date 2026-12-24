import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'qr_content.dart';

/// What each phone does in its own way. The other end is MainActivity.kt; iPhones have none, and
/// there everything answers null.
const _channel = MethodChannel('qriatura/phone');

Future<T?> _ask<T>(String method, [Object? arguments]) async {
  try {
    return await _channel.invokeMethod<T>(method, arguments);
  } on MissingPluginException {
    return null;
  } on PlatformException catch (e) {
    debugPrint('$method: $e');
    return null;
  }
}

/// Calls [onArrival] when, with the app already open, something is shared with it or the button in
/// the quick settings is pressed.
void listenToPhone(VoidCallback onArrival) => _channel.setMethodCallHandler((call) async => onArrival());

/// What another app has shared, only once: a text, the path of a picture, or both.
Future<({String? text, String? image})?> takeShared() async {
  final shared = await _ask<Map<Object?, Object?>>('takeShared');
  return shared == null ? null : (text: shared['text'] as String?, image: shared['image'] as String?);
}

/// "saved", "cancelled", or "settings" if the network has to be added by hand there.
Future<String?> connectToWifi(QrContent wifi) => _ask('connect', {
      'name': wifi.wifiName,
      'password': wifi.wifiPassword,
      'type': wifi.wifiType,
      'isHidden': wifi.isWifiHidden,
    });

/// False if the button has to be added by hand.
Future<bool> addQuickButton() async => await _ask<bool>('addTile') ?? false;
