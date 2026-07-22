List<String> getApiHosts() {
  const dartDefineHosts = String.fromEnvironment('API_HOSTS');
  if (dartDefineHosts.isNotEmpty) {
    return dartDefineHosts
        .split(',')
        .map((host) => host.trim())
        .where((host) => host.isNotEmpty)
        .toList();
  }

  const dartDefineHost = String.fromEnvironment('API_HOST');
  if (dartDefineHost.isNotEmpty) return [dartDefineHost];

  return ['localhost'];
}

String getApiHost() {
  return getApiHosts().first;
}
