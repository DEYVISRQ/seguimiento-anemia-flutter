class NinoSeguimiento {
  final String idPaciente;
  final String dni;
  final String nombreCompleto;
  final String microRed;
  final String nombreEstablecimiento;
  final String etapaPorTiempo;
  final String estadoPr;

  NinoSeguimiento({
    required this.idPaciente,
    required this.dni,
    required this.nombreCompleto,
    required this.microRed,
    required this.nombreEstablecimiento,
    required this.etapaPorTiempo,
    required this.estadoPr,
  });

  factory NinoSeguimiento.fromJson(Map<String, dynamic> json) {
    return NinoSeguimiento(
      idPaciente: (json['id_Paciente'] ?? '').toString(),
      dni: (json['dni'] ?? '').toString(),
      nombreCompleto: (json['nombre_Completo'] ?? '').toString(),
      microRed: (json['microRed'] ?? '').toString(),
      nombreEstablecimiento: (json['nombre_Establecimiento'] ?? '').toString(),
      etapaPorTiempo: (json['etapa_Por_Tiempo'] ?? '').toString(),
      estadoPr: (json['estado_PR'] ?? '').toString(),
    );
  }
}