import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'database_helper.dart';
import 'editar_medicao.dart';

class ListaMedicoesPage extends StatefulWidget {
  const ListaMedicoesPage({super.key});

  @override
  State<ListaMedicoesPage> createState() => _ListaMedicoesPageState();
}

class _ListaMedicoesPageState extends State<ListaMedicoesPage> {
  List<int> _anosDisponiveis = [];
  int? _anoSelecionado;
  Future<List<Map<String, dynamic>>>? _medicoesFuture;

  @override
  void initState() {
    super.initState();
    _inicializarDados();
  }

  void _inicializarDados() async {
    final todos = await DatabaseHelper.instance.queryAllMedicoes();
    Set<int> anosSet = {};
    for (var item in todos) {
      try {
        DateTime data = DateFormat('dd/MM/yyyy').parse(item['data']);
        anosSet.add(data.year);
      } catch (_) {}
    }

    List<int> anosOrdenados = anosSet.toList()..sort((a, b) => b.compareTo(a));

    setState(() {
      _anosDisponiveis = anosOrdenados.isEmpty ? [DateTime.now().year] : anosOrdenados;
      _anoSelecionado = _anosDisponiveis.first;
      _carregarMedicoes();
    });
  }

  void _carregarMedicoes() {
    if (_anoSelecionado == null) return;
    setState(() {
      _medicoesFuture =
          DatabaseHelper.instance.queryAllMedicoes().then((todasMedicoes) {
        var medicoesFiltradas = todasMedicoes.where((medicao) {
          try {
            return DateFormat('dd/MM/yyyy').parse(medicao['data']).year ==
                _anoSelecionado;
          } catch (e) {
            return false;
          }
        }).toList();

        // Ordena a lista em ordem cronológica inversa (mais recente primeiro)
        medicoesFiltradas.sort((a, b) {
          try {
            final dataA = DateFormat('dd/MM/yyyy HH:mm').parse('${a['data']} ${a['hora']}');
            final dataB = DateFormat('dd/MM/yyyy HH:mm').parse('${b['data']} ${b['hora']}');
            return dataB.compareTo(dataA);
          } catch (e) { return 0; }
        });
        return medicoesFiltradas;
      });
    });
  }

  void _navegarParaEdicao(Map<String, dynamic> medicao) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditarMedicaoPage(medicao: medicao),
      ),
    );
    // Recarrega os dados ao voltar da tela de edição
    _carregarMedicoes();
  }

  void _excluirMedicao(int id) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Exclusão'),
        content: const Text('Tem certeza de que deseja excluir este registro?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Excluir', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmado == true) {
      await DatabaseHelper.instance.deleteMedicao(id).then((_) => _carregarMedicoes());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Registros de $_anoSelecionado"),
      ),
      body: Column(
        children: [
          if (_anosDisponiveis.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
              child: DropdownButton<int>(
                value: _anoSelecionado,
                isExpanded: true,
                items: _anosDisponiveis.map((ano) => DropdownMenuItem(value: ano, child: Text("Ano: $ano"))).toList(),
                onChanged: (novoAno) {
                  if (novoAno != null) {
                    setState(() {
                      _anoSelecionado = novoAno;
                    });
                    _carregarMedicoes();
                  }
                },
              ),
            ),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _medicoesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting || _anoSelecionado == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text("Erro ao carregar dados: ${snapshot.error}"));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Text("Nenhum registro encontrado para o ano de $_anoSelecionado."),
                  );
                }
                final medicoes = snapshot.data!;
                return ListView.builder(
                  itemCount: medicoes.length,
                  itemBuilder: (context, index) {
                    final medicao = medicoes[index];
                    return ListTile(
                      title: Text("Valor: ${medicao['valor']}"),
                      subtitle: Text("Data: ${medicao['data']} - Hora: ${medicao['hora']}"),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () => _navegarParaEdicao(medicao),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.redAccent),
                            onPressed: () => _excluirMedicao(medicao['id']),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}