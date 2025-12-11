import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:8000/pontos_monitoramento/';
  static const String leiturasUrl = 'http://10.0.2.2:8000/leituras_historico/';

  static Future<List<dynamic>> buscarPontos() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Erro ao carregar pontos de monitoramento');
      }
    } catch (e) {
      throw Exception('Erro de conexão: $e');
    }
  }

  static Future<String> registrarPonto(Map<String, dynamic> dados) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(dados),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return "✅ Ponto registrado com sucesso!";
      } else {
        return "❌ Erro ao registrar: ${response.body}";
      }
    } catch (e) {
      return "❌ Erro de conexão: $e";
    }
  }

  static Future<String> modificarPonto(int id, Map<String, dynamic> dados) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl$id'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(dados),
      );
      if (response.statusCode == 200) {
        return "✅ Atualização salva com sucesso!";
      } else {
        return "❌ Erro ao atualizar: ${response.body}";
      }
    } catch (e) {
      return "❌ Erro de conexão: $e";
    }
  }

  static Future<List<dynamic>> obterLeituras(int id, String de, String ate) async {
    final response = await http.post(
      Uri.parse(leiturasUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "sensor_id": id,
        "de": de,
        "ate": ate
      }),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erro ao carregar leituras do gráfico');
    }
  }
}