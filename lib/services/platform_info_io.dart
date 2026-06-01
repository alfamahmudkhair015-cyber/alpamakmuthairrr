import 'dart:io';

const _apiHostFromDefine = String.fromEnvironment('API_HOST', defaultValue: '');

String getApiHost() {
  if (_apiHostFromDefine.isNotEmpty) {
    return _apiHostFromDefine;
  }

  return '10.10.30.67';
}
