import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'database_helper.dart';

class DailyChartPage extends StatefulWidget {
  const DailyChartPage({super.key});

  @override
  State<DailyChartPage> createState() => _DailyChartPageState();
}

class _DailyChartPageState extends State<DailyChartPage> {
  List<Map<String, dynamic>> _dadosFiltrados = [];
  List<int> _anosDisponiveis = []; // Variável para os anos dinâmicos
  int _anoSelecionado = DateTime.now().year;
  int _mesSelecionado = DateTime.now().month;

  @override
  void initState() {
    super.initState();
    _carregarAnosEAtualizar(); // Carrega os anos e, em seguida, os dados
  }

  // Lógica para carregar anos dinamicamente do banco
  void _carregarAnosEAtualizar() async {
    final todos = await DatabaseHelper.instance.queryAllMedicoes();
    
    Set<int> anosSet = {};
    for (var item in todos) {
      try {
        String dataStr = item['data'].toString().trim();
        int ano = int.parse(dataStr.split('/')[2]);
        anosSet.add(ano);
      } catch (_) {}
    }
    
    List<int> anosOrdenados = anosSet.toList()..sort((a, b) => b.compareTo(a));

    setState(() {
      _anosDisponiveis = anosOrdenados.isEmpty ? [DateTime.now().year] : anosOrdenados;
      if (!_anosDisponiveis.contains(_anoSelecionado)) {
        _anoSelecionado = _anosDisponiveis.first;
      }
    });
    
    _atualizarDados();
  }

  void _atualizarDados() async {
    final todos = await DatabaseHelper.instance.queryAllMedicoes();
    
    final filtrados = todos.where((item) {
      try {
        String dataStr = item['data'].toString().trim();
        List<String> partes = dataStr.split('/');
        if (partes.length != 3) return false;
        int mes = int.parse(partes[1]);
        int ano = int.parse(partes[2]);
        return mes == _mesSelecionado && ano == _anoSelecionado;
      } catch (e) {
        return false;
      }
    }).toList();

    setState(() {
      _dadosFiltrados = filtrados;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.green,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Text(
            "Diário de Glicemia",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 20.0, bottom: 8.0),
              child: Text(
                "Evolução Mensal",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  // Dropdown dinâmico de anos
                  DropdownButton<int>(
                    value: _anosDisponiveis.contains(_anoSelecionado) ? _anoSelecionado : null,
                    items: _anosDisponiveis.map((a) => DropdownMenuItem(value: a, child: Text("$a"))).toList(),
                    onChanged: (val) { 
                      setState(() => _anoSelecionado = val!); 
                      _atualizarDados(); 
                    },
                  ),
                  DropdownButton<int>(
                    value: _mesSelecionado,
                    items: List.generate(12, (i) => i + 1).map((m) => DropdownMenuItem(value: m, child: Text("Mês $m"))).toList(),
                    onChanged: (val) { setState(() => _mesSelecionado = val!); _atualizarDados(); },
                  ),
                ],
              ),
            ),
            Container(
              height: 600,
              padding: const EdgeInsets.fromLTRB(16, 20, 20, 20),
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 350,
                  extraLinesData: ExtraLinesData(
                    horizontalLines: [
                      HorizontalLine(
                        y: 126,
                        color: const Color.fromARGB(255, 9, 78, 32).withValues(alpha: 0.5),
                        strokeWidth: 2,
                        dashArray: [5, 5],
                        label: HorizontalLineLabel(
                          show: true,
                          labelResolver: (_) => 'Limite: 126 - Precisa de avaliação e tratamento.' ,
                          alignment: Alignment.topRight,
                          style: const TextStyle(color: Colors.black87),
                        ),
                      ),
                      HorizontalLine(
                        y: 250,
                        color: Colors.amber.withValues(alpha: 0.8),
                        strokeWidth: 2,
                        dashArray: [5, 5],
                        label: HorizontalLineLabel(
                          show: true,
                          labelResolver: (_) => 'Alerta: 250 - Hiperglicemia',
                          alignment: Alignment.topRight,
                          style: const TextStyle(color: Colors.black87),
                        ),
                      ),
                      HorizontalLine(
                        y: 300,
                        color: const Color.fromARGB(255, 255, 7, 7).withValues(alpha: 0.8),
                        strokeWidth: 2,
                        dashArray: [5, 5],
                        label: HorizontalLineLabel(
                          show: true,
                          labelResolver: (_) => 'Alerta: 300 - Hiperglicemia grave',
                          alignment: Alignment.topRight,
                          style: const TextStyle(color: Colors.black87),
                        ),
                      ),
                    ],
                  ),
                  gridData: const FlGridData(
                    show: true, 
                    drawVerticalLine: false,
                    horizontalInterval: 10,
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true, 
                        reservedSize: 40,
                        interval: 10,
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 2,
                        getTitlesWidget: (value, meta) => Text(
                          value.toInt().toString(), 
                          style: const TextStyle(fontSize: 9)
                        ),
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(
                    show: true, 
                    border: Border.all(color: Colors.grey.withValues(alpha: 0.2))
                  ),
                  barGroups: List.generate(31, (index) {
                    int dia = index + 1;
                    var registro = _dadosFiltrados.firstWhere(
                      (e) => int.parse(e['data'].toString().split('/')[0]) == dia,
                      orElse: () => {'valor': 0.0},
                    );
                    
                    double valor = (registro['valor'] as num).toDouble();
                    
                    return BarChartGroupData(
                      x: dia,
                      barRods: [
                        BarChartRodData(
                          toY: valor,
                          color: valor == 0 ? Colors.transparent : (valor > 126 ? Colors.red : const Color.fromARGB(255, 98, 136, 84)),
                          width: 6,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}