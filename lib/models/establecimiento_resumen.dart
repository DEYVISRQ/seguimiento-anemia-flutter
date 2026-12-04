class EstablecimientoResumen {
  final String idEstablecimiento;
  final String nombreEstablecimiento;
  final int totalNinos;

  EstablecimientoResumen({
    required this.idEstablecimiento,
    required this.nombreEstablecimiento,
    required this.totalNinos,
  });

  factory EstablecimientoResumen.fromJson(Map<String, dynamic> json) {
    return EstablecimientoResumen(
      idEstablecimiento: (json['id_Establecimiento'] ?? '').toString(),
      nombreEstablecimiento: (json['nombre_Establecimiento'] ?? '').toString(),
      totalNinos: (json['total_Ninos'] as num? ?? 0).toInt(),
    );
  }
}