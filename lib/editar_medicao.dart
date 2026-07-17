import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'database_helper.dart';

class EditarMedicaoPage extends StatefulWidget {
  final Map<String, dynamic> medicao;

  const EditarMedicaoPage({super.key, required this.medicao});

  @override
  State<EditarMedicaoPage> createState() => _EditarMedicaoPageState();
}

class _EditarMedicaoPageState extends State<EditarMedicaoPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _valorController;
  // Inicializa com valores padrão para evitar LateInitializationError
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();

  @override
  void initState() {
    super.initState();

    _valorController = TextEditingController(text: widget.medicao['valor'].toString());
    
    // Tenta fazer o parse da data e hora recebidas, se falhar, mantém os valores padrão.
    try {
      _selectedDate = DateFormat('dd/MM/yyyy').parse(widget.medicao['data'] as String);
    } catch (_) {
      // Mantém o valor padrão se o parse falhar
    } 

    try {
      final timeParts = (widget.medicao['hora'] as String).split(':');
      _selectedTime = TimeOfDay(hour: int.parse(timeParts[0]), minute: int.parse(timeParts[1]));
    } catch (_) {
      // Mantém o valor padrão se o parse falhar
    }
  }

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

  Future<void> _selecionarHora(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  void _atualizarDados() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    try {
      String dataFormatada = DateFormat('dd/MM/yyyy', 'pt_BR').format(_selectedDate);
      String horaFormatada = _selectedTime.format(context);
      double valor = double.parse(_valorController.text);

      int updatedRows = await DatabaseHelper.instance.updateMedicao({
        'id': widget.medicao['id'],
        'data': dataFormatada,
        'hora': horaFormatada,
        'valor': valor,
      });

      if (!mounted) return;

      if (updatedRows > 0) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Medição atualizada com sucesso!'),
              backgroundColor: Colors.green),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Falha ao atualizar a medição.'),
              backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Ocorreu um erro: $e'),
            backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Editar Medição")),
      body: SingleChildScrollView(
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
              ListTile(
                title: Text("Hora: ${_selectedTime.format(context)}"),
                trailing: const Icon(Icons.access_time),
                onTap: () => _selecionarHora(context),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _valorController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Valor da Glicemia (mg/dL)", border: OutlineInputBorder()),
                validator: (value) => (value == null || value.isEmpty) ? 'Por favor, digite um valor' : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: _atualizarDados, child: const Text("Salvar Alterações")),
            ],
          ),
        ),
      ),
    );
  }
}