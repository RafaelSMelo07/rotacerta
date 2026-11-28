import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ClimaScreen extends StatefulWidget {
  const ClimaScreen({super.key});

  @override
  State<ClimaScreen> createState() => _ClimaScreenState();
}

class _ClimaScreenState extends State<ClimaScreen> {
  final ApiService _apiService = ApiService();
  Map<String, dynamic>? _climaAtual;
  bool _carregando = false;

  String _regiaoSelecionada = 'São Caetano do Sul';
  final Map<String, List<double>> _regioes = {
    'São Caetano do Sul': [-23.6229, -46.5548],
    'Santo André': [-23.6639, -46.5383],
    'São Bernardo do Campo': [-23.6944, -46.5654],
    'Mauá': [-23.6677, -46.4613],
    'Diadema': [-23.6861, -46.6228],
    'São Paulo (Centro)': [-23.5505, -46.6333],
  };

  @override
  void initState() {
    super.initState();
    _carregarClima();
  }

  void _carregarClima() async {
    setState(() => _carregando = true);
    final coords = _regioes[_regiaoSelecionada]!;
    final dados = await _apiService.buscarClima(coords[0], coords[1]);
    setState(() {
      _climaAtual = dados;
      _carregando = false;
    });
  }

  Map<String, dynamic> _avaliarSeguranca(int code, double vento) {
    if (code >= 51 || vento > 35) {
      return {
        'status': 'Atenção Redobrada: Pista molhada ou vento forte',
        'descricao': 'Céu com chuva/instabilidade. Use capa e reduza a velocidade.',
        'cor': Colors.orange[800],
        'fundo': Colors.orange[50],
        'icone': Icons.warning_amber_rounded,
      };
    }
    return {
      'status': 'Condição Favorável para Rodar',
      'descricao': code == 0 ? 'Céu limpo e boa visibilidade na via.' : 'Tempo parcialmente nublado, sem chuva no momento.',
      'cor': Colors.green[800],
      'fundo': Colors.green[50],
      'icone': Icons.check_circle_outline,
    };
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Monitoramento Climático',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              IconButton(
                onPressed: _carregarClima,
                icon: const Icon(Icons.refresh),
                tooltip: 'Atualizar agora',
              ),
            ],
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _regiaoSelecionada,
            decoration: const InputDecoration(
              labelText: 'Região de destino',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.map_outlined),
            ),
            items: _regioes.keys.map((cidade) {
              return DropdownMenuItem(value: cidade, child: Text(cidade));
            }).toList(),
            onChanged: (valor) {
              if (valor != null) {
                setState(() => _regiaoSelecionada = valor);
                _carregarClima();
              }
            },
          ),
          const SizedBox(height: 20),
          if (_carregando)
            const Padding(
              padding: EdgeInsets.all(40.0),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_climaAtual != null) ...[
            Builder(builder: (context) {
              final int code = _climaAtual!['weather_code'] ?? 0;
              final double vento = (_climaAtual!['wind_speed_10m'] ?? 0).toDouble();
              final alerta = _avaliarSeguranca(code, vento);

              return Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: alerta['fundo'],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: alerta['cor']),
                    ),
                    child: Row(
                      children: [
                        Icon(alerta['icone'], color: alerta['cor'], size: 32),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                alerta['status'],
                                style: TextStyle(fontWeight: FontWeight.bold, color: alerta['cor']),
                              ),
                              const SizedBox(height: 2),
                              Text(alerta['descricao'], style: const TextStyle(fontSize: 13)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          Text(
                            '${_climaAtual!['temperature_2m']} °C',
                            style: const TextStyle(fontSize: 42, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'Sensação térmica: ${_climaAtual!['apparent_temperature']} °C',
                            style: TextStyle(color: Colors.grey[700]),
                          ),
                          const Divider(height: 28),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Column(
                                children: [
                                  const Icon(Icons.air, color: Colors.blueGrey),
                                  const SizedBox(height: 4),
                                  const Text('Vento', style: TextStyle(fontSize: 12, color: Colors.grey)),
                                  Text('${_climaAtual!['wind_speed_10m']} km/h',
                                      style: const TextStyle(fontWeight: FontWeight.bold)),
                                ],
                              ),
                              Column(
                                children: [
                                  const Icon(Icons.water_drop_outlined, color: Colors.blue),
                                  const SizedBox(height: 4),
                                  const Text('Umidade', style: TextStyle(fontSize: 12, color: Colors.grey)),
                                  Text('${_climaAtual!['relative_humidity_2m']}%',
                                      style: const TextStyle(fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }),
          ],
        ],
      ),
    );
  }
}
