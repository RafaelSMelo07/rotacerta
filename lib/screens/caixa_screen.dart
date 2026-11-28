import 'package:flutter/material.dart';
import '../services/api_service.dart';

class CaixaScreen extends StatefulWidget {
  const CaixaScreen({super.key});

  @override
  State<CaixaScreen> createState() => _CaixaScreenState();
}

class _CaixaScreenState extends State<CaixaScreen> {
  final TextEditingController _descricaoController = TextEditingController();
  final TextEditingController _valorController = TextEditingController();
  final ApiService _apiService = ApiService();

  String _tipoSelecionado = 'Ganho';
  String _cotacaoDolar = 'Carregando...';

  final List<Map<String, dynamic>> _movimentacoes = [];

  @override
  void initState() {
    super.initState();
    _buscarIndice();
  }

  void _buscarIndice() async {
    final valor = await _apiService.buscarCotacaoDolar();
    setState(() {
      _cotacaoDolar = valor != null ? 'R\$ ${double.parse(valor).toStringAsFixed(2)}' : 'Indisponível';
    });
  }

  double get _totalGanhos => _movimentacoes
      .where((m) => m['tipo'] == 'Ganho')
      .fold(0.0, (soma, item) => soma + item['valor']);

  double get _totalGastos => _movimentacoes
      .where((m) => m['tipo'] == 'Gasto')
      .fold(0.0, (soma, item) => soma + item['valor']);

  double get _saldoLiquido => _totalGanhos - _totalGastos;

  void _registrarLancamento() {
    final valor = double.tryParse(_valorController.text.replaceAll(',', '.')) ?? 0.0;
    if (valor <= 0) return;

    final desc = _descricaoController.text.trim().isEmpty
        ? (_tipoSelecionado == 'Ganho' ? 'Entrega realizada' : 'Abastecimento / Custo')
        : _descricaoController.text.trim();

    setState(() {
      _movimentacoes.insert(0, {
        'descricao': desc,
        'valor': valor,
        'tipo': _tipoSelecionado,
      });
      _descricaoController.clear();
      _valorController.clear();
    });
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.blueGrey[50],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.trending_up, size: 18, color: Colors.blueGrey),
                const SizedBox(width: 8),
                Text(
                  'Referência Câmbio/Combustível (AwesomeAPI): $_cotacaoDolar',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            elevation: 2,
            color: _saldoLiquido >= 0 ? Colors.green[50] : Colors.red[50],
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const Text('Saldo Líquido do Dia', style: TextStyle(fontSize: 14)),
                  Text(
                    'R\$ ${_saldoLiquido.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: _saldoLiquido >= 0 ? Colors.green[800] : Colors.red[800],
                    ),
                  ),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Text('Ganhos: R\$ ${_totalGanhos.toStringAsFixed(2)}',
                          style: TextStyle(color: Colors.green[800], fontWeight: FontWeight.w600)),
                      Text('Gastos: R\$ ${_totalGastos.toStringAsFixed(2)}',
                          style: TextStyle(color: Colors.red[800], fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Novo Lançamento', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _descricaoController,
                  decoration: const InputDecoration(
                    labelText: 'Descrição (ex: Gasolina)',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _valorController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Valor R\$',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'Ganho', label: Text('Ganho'), icon: Icon(Icons.arrow_upward)),
                    ButtonSegment(value: 'Gasto', label: Text('Gasto'), icon: Icon(Icons.arrow_downward)),
                  ],
                  selected: {_tipoSelecionado},
                  onSelectionChanged: (novo) {
                    setState(() => _tipoSelecionado = novo.first);
                  },
                ),
              ),
              const SizedBox(width: 10),
              FilledButton(
                onPressed: _registrarLancamento,
                child: const Text('Lançar'),
              ),
            ],
          ),
          const Divider(height: 28),
          const Text('Extrato de Hoje', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (_movimentacoes.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'Nenhum lançamento registrado hoje.',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _movimentacoes.length,
              itemBuilder: (context, index) {
                final mov = _movimentacoes[index];
                final isGanho = mov['tipo'] == 'Ganho';
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isGanho ? Colors.green[100] : Colors.red[100],
                      child: Icon(
                        isGanho ? Icons.add : Icons.remove,
                        color: isGanho ? Colors.green[800] : Colors.red[800],
                      ),
                    ),
                    title: Text(mov['descricao'], style: const TextStyle(fontWeight: FontWeight.w600)),
                    trailing: Text(
                      '${isGanho ? '+' : '-'} R\$ ${mov['valor'].toStringAsFixed(2)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isGanho ? Colors.green[800] : Colors.red[800],
                      ),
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
