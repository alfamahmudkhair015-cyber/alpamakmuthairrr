import 'dart:io';

const _apiHostFromDefine = String.fromEnvironment('API_HOST', defaultValue: '');

String getApiHost() {
  if (_apiHostFromDefine.isNotEmpty) {
    return _apiHostFromDefine;
  }

  // Gunakan IP LAN komputer untuk semua platform.
  // Ini memastikan perangkat Android fisik bisa terhubung ke backend Node.js.
  return '192.168.160.230';
}

final String baseUrl = "http://${getApiHost()}:3001/api";
