import 'package:flutter/foundation.dart';

const _apiBaseUrlOverride = String.fromEnvironment('API_BASE_URL');

String get apiBaseUrl {
  if (_apiBaseUrlOverride.isNotEmpty) {
    return _apiBaseUrlOverride;
  }

  if (kIsWeb) {
    return 'http://localhost/car_hire_api';
  }

  return switch (defaultTargetPlatform) {
    TargetPlatform.android => 'http://10.0.2.2/car_hire_api',
    _ => 'http://localhost/car_hire_api',
  };
}
