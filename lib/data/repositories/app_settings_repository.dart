import 'package:dio/dio.dart';

import '../models/app_settings.dart';

/// Contact and information links (`GET /app-settings`).
abstract interface class AppSettingsRepository {
  /// Loaded once; a later call reuses it unless [refresh] is true.
  Future<AppSettings> load({bool refresh = false});
}

class ApiAppSettingsRepository implements AppSettingsRepository {
  ApiAppSettingsRepository(this._dio);

  final Dio _dio;
  AppSettings? _cached;

  @override
  Future<AppSettings> load({bool refresh = false}) async {
    if (!refresh && _cached != null) return _cached!;
    final r = await _dio.get<Map<String, dynamic>>('/app-settings');
    return _cached = AppSettings.fromJson(r.data ?? const {});
  }
}
