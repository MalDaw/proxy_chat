class PeerModel {
  final String username;
  final int port;
  final DateTime lastSeen;
  final String ipAddress;

  PeerModel({
    required this.username,
    required this.port,
    required this.lastSeen,
    required this.ipAddress,
  });


  PeerModel copyWith({
    String? username,
    int? port,
    DateTime? lastSeen,
    String? ipAddress,
  }) {
    return PeerModel(
      username: username ?? this.username,
      port: port ?? this.port,
      lastSeen: lastSeen ?? this.lastSeen,
      ipAddress: ipAddress ?? this.ipAddress,
    );
  }
}