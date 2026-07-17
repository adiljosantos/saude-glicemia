import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'database_helper.dart';

class ChartPage extends StatefulWidget {
  const ChartPage({super.key});

  @override
  State<ChartPage> createState() => _ChartPageState();
}

class _ChartPageState extends State<ChartPage> {
  List<Map<String, dynamic>> _todasMedicoes = [];
  List<int> _anosDisponiveis = []; // Lista dinâmica de anos
  int _anoSelecionado = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  void _carregarDados() async {
    final dados = await DatabaseHelper.instance.queryAllMedicoes();
    
    // Extrai anos únicos dinamicamente
    Set<int> anosSet = {};
    for (var item in dados) {
      try {
        DateTime data = DateFormat('dd/MM/yyyy').parse(item['data']);
        anosSet.add(data.year);
      } catch (_) {}
    }
    
    List<int> anosOrdenados = anosSet.toList()..sort((a, b) => b.compareTo(a));

    setState(() {
      _todasMedicoes = dados;
      _anosDisponiveis = anosOrdenados.isEmpty ? [DateTime.now().year] : anosOrdenados;
      if (!_anosDisponiveis.contains(_anoSelecionado)) {
        _anoSelecionado = _anosDisponiveis.first;
      }
    });
  }

  List<BarChartGroupData> _gerarDadosMensais() {
    return List.generate(12, (index) {
      int mes = index + 1;
      var medicoesDoMes = _todasMedicoes.where((item) {
        DateTime data = DateFormat('dd/MM/yyyy').parse(item['data']);
        return data.month == mes && data.year == _anoSelecionado;
      }).toList();

      double media = medicoesDoMes.isEmpty
          ? 0
          : medicoesDoMes.map((e) => (e['valor'] as num).toDouble())
              .reduce((a, b) => a + b) / medicoesDoMes.length;

      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: media,
            color: (media <= 126 && media > 0) ? Colors.green : Colors.redAccent,
            width: 16,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      );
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
            "Evolução Anual",
            style:
                TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: DropdownButton<int>(
              value: _anosDisponiveis.contains(_anoSelecionado) ? _anoSelecionado : null,
              items: _anosDisponiveis.map((a) => DropdownMenuItem(value: a, child: Text("Ano: $a"))).toList(),
              onChanged: (val) => setState(() => _anoSelecionado = val!),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 50),
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 350,
                  barGroups: _gerarDadosMensais(),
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
                        // ignore: deprecated_member_use
                        color: Colors.amber.withOpacity(0.8),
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
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const style = TextStyle(fontSize: 10, fontWeight: FontWeight.bold);
                          List<String> meses = ['Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun', 'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez'];
                          return Text(meses[value.toInt()], style: style);
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        interval: 10,
                        getTitlesWidget: (value, meta) => Text(value.toInt().toString(), style: const TextStyle(fontSize: 10)),
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}