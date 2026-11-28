import 'package:flutter/material.dart';
import '../services/api_service.dart';

class CepScreen extends StatefulWidget {
  const CepScreen({super.key});

  @override
  State<CepScreen> createState() => _CepScreenState();
}

class _CepScreenState extends State<CepScreen> {
  final TextEditingController _cepController = TextEditingController();
  final TextEditingController _numeroController = TextEditingController();
  final ApiService _apiService = ApiService();

  Map<String, dynamic>? _enderecoEncontrado;
  bool _carregando = false;
  String? _mensagemErro;

  final List<Map<String, dynamic>> _listaEntregas = [];

  void _consultarCep() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _carregando = true;
      _mensagemErro = null;
      _enderecoEncontrado = null;
    });

    final resultado = await _apiService.buscarCep(_cepController.text);

    setState(() {
      _carregando = false;
      if (resultado != null) {
        _enderecoEncontrado = resultado;
      } else {
        _mensagemErro = 'CEP inválido ou não encontrado.';
      }
    });
  }

  void _adicionarNaRota() {
    if (_enderecoEncontrado == null) return;
    final numero = _numeroController.text.trim().isEmpty ? 'S/N' : _numeroController.text.trim();

    setState(() {
      _listaEntregas.insert(0, {
        'rua': '${_enderecoEncontrado!['logradouro']}, nº $numero',
        'bairro': '${_enderecoEncontrado!['bairro']} - ${_enderecoEncontrado!['localidade']}',
        'cep': _enderecoEncontrado!['cep'],
        'concluida': false,
      });
      _enderecoEncontrado = null;
      _cepController.clear();
      _numeroController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Parada adicionada à rota de hoje!'), duration: Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Montar Rota de Entregas',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _cepController,
                  keyboardType: TextInputType.number,
                  maxLength: 9,
                  decoration: const InputDecoration(
                    labelText: 'CEP',
                    hintText: '09521-310',
                    counterText: '',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.pin_drop_outlined),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 18)),
                  onPressed: _carregando ? null : _consultarCep,
                  child: _carregando
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Buscar'),
                ),
              ),
            ],
          ),
          if (_mensagemErro != null) ...[
            const SizedBox(height: 10),
            Text(_mensagemErro!, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w500)),
          ],
          if (_enderecoEncontrado != null) ...[
            const SizedBox(height: 14),
            Card(
              elevation: 2,
              color: Colors.blue[50],
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _enderecoEncontrado!['logradouro'] ?? 'Logradouro não informado',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    Text('${_enderecoEncontrado!['bairro']} • ${_enderecoEncontrado!['localidade']}/${_enderecoEncontrado!['uf']}'),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _numeroController,
                            decoration: const InputDecoration(
                              labelText: 'Número / Bloco',
                              isDense: true,
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        FilledButton.icon(
                          onPressed: _adicionarNaRota,
                          icon: const Icon(Icons.add),
                          label: const Text('Salvar Rota'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
          const Divider(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Paradas do Dia',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Chip(label: Text('${_listaEntregas.length} paradas')),
            ],
          ),
          const SizedBox(height: 8),
          if (_listaEntregas.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'Nenhuma entrega salva ainda.\nBusque um CEP acima para montar sua rota.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _listaEntregas.length,
              itemBuilder: (context, index) {
                final item = _listaEntregas[index];
                final bool concluida = item['concluida'];
                return Card(
                  color: concluida ? Colors.grey[100] : Colors.white,
                  child: ListTile(
                    leading: Checkbox(
                      value: concluida,
                      onChanged: (val) {
                        setState(() {
                          item['concluida'] = val ?? false;
                        });
                      },
                    ),
                    title: Text(
                      item['rua'],
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        decoration: concluida ? TextDecoration.lineThrough : null,
                        color: concluida ? Colors.grey : Colors.black87,
                      ),
                    ),
                    subtitle: Text('${item['bairro']} (CEP: ${item['cep']})'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      onPressed: () {
                        setState(() {
                          _listaEntregas.removeAt(index);
                        });
                      },
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
