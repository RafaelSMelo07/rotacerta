import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // API 1: ViaCEP para consulta rapida de endereco
  Future?> buscarCep(String cep) async {
    final cepLimpo = cep.replaceAll(RegExp(r'[^0-9]'), '');
    if (cepLimpo.length != 8) return null;

    final url = Uri.parse('https://viacep.com.br/ws/$cepLimpo/json/');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final dados = jsonDecode(response.body);
      if (dados.containsKey('erro')) return null;
      return dados;
    }
    return null;
  }

  // API 2: Open-Meteo com temperatura, sensacao termica, umidade e vento
  Future?> buscarClima(double lat, double lon) async {
    final url = Uri.parse(
      'https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m',
    );
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final dados = jsonDecode(response.body);
      return dados['current'];
    }
    return null;
  }

  // API 3: AwesomeAPI para cotacao em tempo real (USD-BRL)
  Future<String?> buscarCotacaoDolar() async {
    final url = Uri.parse('https://economia.awesomeapi.com.br/json/last/USD-BRL');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final dados = jsonDecode(response.body);
      return dados['USDBRL']['bid'];
    }
    return null;
  }
}
