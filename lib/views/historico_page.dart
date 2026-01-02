import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../services/financeiro_service.dart';
import '../models/lancamento.dart';
import 'edicao_lancamento_page.dart';

class HistoricoPage extends StatelessWidget {
  const HistoricoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final service = FinanceiroService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('HISTÓRICO'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Banner Informativo
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
            decoration: const BoxDecoration(
              color: Color(0xFF1E293B),
            ),
            child: Row(
              children: [
                const Icon(Icons.history_rounded, color: Colors.white, size: 28),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Linha do Tempo', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('Todos os lançamentos agrupados', style: GoogleFonts.inter(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          
          Expanded(
            child: StreamBuilder<List<Lancamento>>(
              stream: service.getAllLancamentos(),
              builder: (context, snapshot) {
                final lancamentos = snapshot.data ?? [];
                if (lancamentos.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.folder_open_rounded, size: 64, color: Colors.grey.shade300),
                        const SizedBox(height: 16),
                        const Text('Nenhum registro encontrado', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  );
                }

                // Agrupamento por Mês
                Map<String, List<Lancamento>> agrupados = {};
                for (var l in lancamentos) {
                  String mesAno = DateFormat('MMMM yyyy', 'pt_BR').format(l.data).toUpperCase();
                  if (!agrupados.containsKey(mesAno)) agrupados[mesAno] = [];
                  agrupados[mesAno]!.add(l);
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: agrupados.keys.length,
                  itemBuilder: (context, index) {
                    String mes = agrupados.keys.elementAt(index);
                    List<Lancamento> lancamentosDoMes = agrupados[mes]!;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16, top: 8),
                          child: Text(mes, style: GoogleFonts.montserrat(fontWeight: FontWeight.w900, color: const Color(0xFF2563EB), fontSize: 15, letterSpacing: 1)),
                        ),
                        ...lancamentosDoMes.map((l) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: const Color(0xFFF1F5F9)),
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(16),
                              leading: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: l.isFechado ? const Color(0xFFFEF2F2) : const Color(0xFFF0FDF4),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: Text(
                                    DateFormat('dd').format(l.data),
                                    style: TextStyle(color: l.isFechado ? const Color(0xFFEF4444) : const Color(0xFF16A34A), fontWeight: FontWeight.w900, fontSize: 18),
                                  ),
                                ),
                              ),
                              title: Text(l.colaboradorId, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              subtitle: Text('Extras: ${l.horasExtras}h • Vale: R\$ ${l.vales}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                              trailing: l.isFechado 
                                ? const Icon(Icons.lock_rounded, color: Color(0xFFCBD5E1), size: 20)
                                : IconButton(
                                    icon: const Icon(Icons.edit_note_rounded, color: Color(0xFF2563EB), size: 28),
                                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => EdicaoLancamentoPage(lancamento: l))),
                                  ),
                            ),
                          );
                        }),
                      ],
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
