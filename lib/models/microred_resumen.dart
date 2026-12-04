class MicroredResumen {
  final String microRed;
  final int totalEstablecimientos;
  final int totalNinos;

  MicroredResumen({
    required this.microRed,
    required this.totalEstablecimientos,
    required this.totalNinos,
  });

  factory MicroredResumen.fromJson(Map<String, dynamic> json) {
    return MicroredResumen(
      microRed: (json['microRed'] ?? '').toString(),
      totalEstablecimientos: (json['total_Establecimientos'] as num? ?? 0).toInt(),
      totalNinos: (json['total_Ninos'] as num? ?? 0).toInt(),
    );
  }
}