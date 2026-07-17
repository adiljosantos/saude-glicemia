import 'package:flutter/material.dart';
import 'package:saude_app/form_medicao.dart';
// Mantemos apenas os imports necessários. 
// Certifique-se de que ChartPage e DailyChartPage são arquivos distintos.
import 'grafico_anual.dart';
import 'grafico_mensal.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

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
            "Saúde-Glicemia",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView( // Adicionado SingleChildScrollView para evitar overflow
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // --- SEÇÃO DE IMAGEM ---
            Padding(
              padding: const EdgeInsets.only(top: 10.0, bottom: 20.0), // Ajustei um pouco o padding
              child: Center(
                child: Container(
                  width: 200, // Diminuí um pouco a largura
                  height: 290, // Diminuí um pouco a altura para caber melhor na tela
                  decoration: BoxDecoration(
                    color: Colors.transparent, // Adicionado caso a imagem tenha fundo transparente
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        spreadRadius: 2,
                        blurRadius: 5,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.asset(
                    'assets/Medidor.png',
                    fit: BoxFit.contain, // MUDANÇA AQUI: 'contain' mostra a imagem inteira sem cortar
                  ),
                ),
              ),
            ),
            _buildMenuCard(
              context,
              title: "Nova Medição",
              icon: Icons.add_circle_outline,
              color: Colors.blueAccent,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const FormPage()),
                );
              },
            ),
            const SizedBox(height: 20),
            _buildMenuCard(
              context,
              title: "Evolução Anual",
              icon: Icons.bar_chart,
              color: Colors.green,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ChartPage()),
                );
              },
            ),
            const SizedBox(height: 20),
            _buildMenuCard(
              context,
              title: "Diário de Glicemia",
              icon: Icons.calendar_month,
              color: Colors.orange,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const DailyChartPage()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, {required String title, required IconData icon, required Color color, required VoidCallback onTap}) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.all(20),
          width: double.infinity,
          child: Row(
            children: [
              Icon(icon, size: 50, color: color),
              const SizedBox(width: 20),
              Text(
                title,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}