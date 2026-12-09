import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

enum AppLogEvent { telemetryDeliveryFailed }

void logAppEvent(AppLogEvent event) {
  if (kDebugMode) {
    developer.log(event.name, name: 'app.debug');
  }
}
