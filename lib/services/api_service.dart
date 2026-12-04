import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/microred_resumen.dart';
import '../models/establecimiento_resumen.dart';
import '../models/nino_seguimiento.dart';

class ApiService {
  static const String baseUrl = 'https://anemia-api-2026.onrender.com';

  Future<List<MicroredResumen>> obtenerMicroredes() async {
    final url = Uri.parse('$baseUrl/api/microredes');
    final response = await http.get(url).timeout(const Duration(seconds: 60));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((item) => MicroredResumen.fromJson(item)).toList();
    } else {
      throw Exception('Error al cargar microredes (${response.statusCode})');
    }
  }

  Future<List<EstablecimientoResumen>> obtenerEstablecimientos(String microRed) async {
    final encoded = Uri.encodeComponent(microRed);
    final url = Uri.parse('$baseUrl/api/microredes/$encoded/establecimientos');
    final response = await http.get(url).timeout(const Duration(seconds: 60));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((item) => EstablecimientoResumen.fromJson(item)).toList();
    } else {
      throw Exception('Error al cargar establecimientos (${response.statusCode})');
    }
  }

  Future<List<NinoSeguimiento>> obtenerNinos(String idEstablecimiento) async {
    final encoded = Uri.encodeComponent(idEstablecimiento);
    final url = Uri.parse('$baseUrl/api/establecimientos/$encoded/ninos');
    final response = await http.get(url).timeout(const Duration(seconds: 60));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((item) => NinoSeguimiento.fromJson(item)).toList();
    } else {
      throw Exception('Error al cargar niños (${response.statusCode})');
    }
  }
}