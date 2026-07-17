import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; 
import 'database_helper.dart';
import 'lista_medicoes_page.dart'; // Importação da nova página de listagem

class FormPage extends StatefulWidget {
  const FormPage({super.key});

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  DateTime _selectedDate = DateTime.now();

  Future<void> _selecionarData(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      locale: const Locale('pt', 'BR'), 
    );
    
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _saveData() async {
    if (_formKey.currentState!.validate()) {
      String dataFormatada = DateFormat('dd/MM/yyyy', 'pt_BR').format(_selectedDate);
      String horaFormatada = DateFormat('HH:mm', 'pt_BR').format(DateTime.now());
      double valor = double.parse(_controller.text);

      await DatabaseHelper.instance.insertMedicao({
        'data': dataFormatada,
        'hora': horaFormatada,
        'valor': valor,
      });

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Medição salva com sucesso!')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Nova Medição")),
      body: SingleChildScrollView( // Adicionado para evitar overflow
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              ListTile(
                title: Text("Data: ${DateFormat('dd/MM/yyyy', 'pt_BR').format(_selectedDate)}"),
                trailing: const Icon(Icons.calendar_today),
                onTap: () => _selecionarData(context),
              ),
              const SizedBox(height: 10),
              
              TextFormField(
                controller: _controller,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Valor da Glicemia (mg/dL)",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.bloodtype),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Por favor, digite um valor';
                  return null;
                },
              ),
              const SizedBox(height: 20),
              
              // Botão Salvar
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _saveData,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
                  child: const Text("Salvar Medição", style: TextStyle(color: Colors.white, fontSize: 18)),
                ),
              ),
              
              const Padding(
                padding: EdgeInsets.only(top: 16.0),
                child: Text(
                  'ATENÇÃO AOS VALORES\n'
                  'Maior que 300 Hiperglicemia GRAVE: Maior risco de complicações agudas, especialmente se houver sintomas.\n'
                  'Maior que 400 MUITO GRAVE: Necessita de avaliação médica urgente, principalmente se persistente ou acompanhada de sintomas.\n'
                  'Maior que 600 EMERGENCIA MÉDICA: Alto risco de complicações graves.',
                  style: TextStyle(color: Color.fromARGB(255, 187, 43, 32)),
                  textAlign: TextAlign.center,
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Botão para navegar para a Lista de Edição
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context, 
                    MaterialPageRoute(builder: (context) => const ListaMedicoesPage())
                  );
                },
                icon: const Icon(Icons.list),
                label: const Text("Ver ou Editar Registros"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}