import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/financeiro_service.dart';
import '../models/colaborador.dart';

class ListaColaboradoresPage extends StatelessWidget {
  const ListaColaboradoresPage({super.key});

  Color _getRegimeColor(RegimeTrabalho regime) {
    switch (regime) {
      case RegimeTrabalho.diarista:
        return const Color(0xFFFFF7ED); 
      case RegimeTrabalho.clt:
        return const Color(0xFFF0FDF4); 
      case RegimeTrabalho.empreitada:
        return const Color(0xFFFAF5FF); 
    }
  }

  Color _getRegimeTextColor(RegimeTrabalho regime) {
    switch (regime) {
      case RegimeTrabalho.diarista:
        return const Color(0xFFEA580C); 
      case RegimeTrabalho.clt:
        return const Color(0xFF16A34A); 
      case RegimeTrabalho.empreitada:
        return const Color(0xFF9333EA); 
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = FinanceiroService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('COLABORADORES CADASTRADOS'),
      ),
      body: StreamBuilder<List<Colaborador>>(
        stream: service.getColaboradores(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final colaboradores = snapshot.data ?? [];
          if (colaboradores.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person_off_rounded, size: 64, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text('Nenhum colaborador cadastrado', 
                    style: GoogleFonts.inter(color: Colors.grey.shade500)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: colaboradores.length,
            itemBuilder: (context, index) {
              final c = colaboradores[index];
              final bgColor = _getRegimeColor(c.regime);
              final textColor = _getRegimeTextColor(c.regime);

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFF1F5F9)),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    backgroundColor: textColor.withOpacity(0.1),
                    child: Text(c.nome[0].toUpperCase(), 
                      style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
                  ),
                  title: Text(c.nome, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text('CPF: ${c.cpf}', style: const TextStyle(fontSize: 12)),
                      Text('PIX: ${c.chavePix}', style: const TextStyle(fontSize: 12)),
                      Text('Obras: ${c.locaisAtribuidos.join(", ")}', 
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    ],
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: textColor.withOpacity(0.1)),
                    ),
                    child: Text(
                      c.regime.name.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10, 
                        fontWeight: FontWeight.w900, 
                        color: textColor,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
