class Version {
  final String version;
  final String buildNumber;

  Version({required this.version, required this.buildNumber});

  factory Version.fromJSON(Map<String, dynamic> json) {
    return Version(
      version: json['version'] ?? '',
      buildNumber: json['build_number'] ?? '',
    );
  }
}