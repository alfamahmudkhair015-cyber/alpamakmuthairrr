import 'dart:io';

List<String> getApiHosts() {
  // Use comma-separated hosts when running on a real device:
  // flutter run --dart-define=API_HOSTS=192.168.1.10,10.0.2.2
  const dartDefineHosts = String.fromEnvironment('API_HOSTS');
  if (dartDefineHosts.isNotEmpty) {
    return dartDefineHosts
        .split(',')
        .map((host) => host.trim())
        .where((host) => host.isNotEmpty)
        .toList();
  }

  // Keep supporting the single-host override:
  // flutter run --dart-define=API_HOST=192.168.1.10
  const dartDefineHost = String.fromEnvironment('API_HOST');
  if (dartDefineHost.isNotEmpty) return [dartDefineHost];

  final envHosts = Platform.environment['API_HOSTS'];
  if (envHosts != null && envHosts.isNotEmpty) {
    return envHosts
        .split(',')
        .map((host) => host.trim())
        .where((host) => host.isNotEmpty)
        .toList();
  }

  final envHost = Platform.environment['API_HOST'];
  if (envHost != null && envHost.isNotEmpty) return [envHost];

  if (Platform.isAndroid) {
    return [
      // Real device on the same Wi-Fi as the laptop
      '192.168.160.150',
    ];
  }

  return ['localhost'];
}

String getApiHost() {
  return getApiHosts().first;
}
