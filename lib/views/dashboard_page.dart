import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../services/financeiro_service.dart';
import '../models/lancamento.dart';
import '../models/colaborador.dart';
import '../models/local_obra.dart';
import '../utils/relatorio_pdf.dart';
import 'login_page.dart';
import 'lancamento_page.dart';
import 'cadastro_colaborador_page.dart';
import 'cadastro_obra_page.dart';
import 'historico_page.dart';
import 'lista_colaboradores_page.dart';
import 'auditoria_page.dart';

class DashboardPage extends StatelessWidget {
  final Perfil perfil;
  const DashboardPage({super.key, required this.perfil});

  @override
  Widget build(BuildContext context) {
    final service = FinanceiroService();
    final hoje = DateTime.now();

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 160,
                  pinned: true,
                  stretch: true,
                  backgroundColor: const Color(0xFF0F172A),
                  flexibleSpace: FlexibleSpaceBar(
                    centerTitle: false,
                    titlePadding: const EdgeInsets.only(left: 24, bottom: 16),
                    title: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          perfil == Perfil.admin ? 'ADMINISTRATIVO' : 'OPERACIONAL',
                          style: GoogleFonts.inter(color: const Color(0xFF3B82F6), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 2),
                        ),
                        Text(
                          'Painel Geral',
                          style: GoogleFonts.montserrat(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                    background: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            right: -30,
                            top: -30,
                            child: Icon(Icons.shield_moon_rounded, size: 180, color: Colors.white.withOpacity(0.03)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  actions: [
                    IconButton(
                      onPressed: () => Navigator.pushReplacementNamed(context, '/'),
                      icon: const Icon(Icons.power_settings_new_rounded, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                  ],
                ),
                
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                    child: Column(
                      children: [
                        _buildTotalGeralCard(service),
                        const SizedBox(height: 24),
                        _buildQuickMenu(context),
                      ],
                    ),
                  ),
                ),
                
                if (perfil == Perfil.admin) 
                  SliverToBoxAdapter(child: _buildAdminDashboard(context, service)),
                
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('REGISTROS DO DIA', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w900, color: const Color(0xFF64748B), letterSpacing: 1)),
                        if (perfil != Perfil.admin)
                          _buildAddActions(context),
                      ],
                    ),
                  ),
                ),
                
                _buildLancamentosList(service, hoje),
                const SliverToBoxAdapter(child: SizedBox(height: 120)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            child: Text(
              'Copyright © CMdesenvolvimento',
              style: GoogleFonts.inter(color: Colors.grey.withOpacity(0.5), fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 0.5),
            ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: _buildFABs(context),
    );
  }

  Widget _buildQuickMenu(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildMenuIcon(context, 'Histórico', Icons.history_rounded, const Color(0xFF3B82F6), const HistoricoPage()),
          _buildMenuIcon(context, 'Pessoal', Icons.people_alt_rounded, const Color(0xFF10B981), const ListaColaboradoresPage()),
          if (perfil == Perfil.admin)
            _buildMenuIcon(context, 'Auditoria', Icons.gavel_rounded, const Color(0xFFF59E0B), const AuditoriaPage()),
        ],
      ),
    );
  }

  Widget _buildMenuIcon(BuildContext context, String label, IconData icon, Color color, Widget page) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => page)),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(15)),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 8),
          Text(label, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
        ],
      ),
    );
  }

  Widget _buildTotalGeralCard(FinanceiroService service) {
    return StreamBuilder<List<Lancamento>>(
      stream: service.getLancamentosDoDia(DateTime.now()),
      builder: (context, snapshot) {
        final lancamentos = snapshot.data ?? [];
        double totalSimulado = lancamentos.length * 150.0; 

        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [BoxShadow(color: const Color(0xFF0F172A).withOpacity(0.3), blurRadius: 25, offset: const Offset(0, 10))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('SALDO ACUMULADO HOJE', style: GoogleFonts.inter(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                  const Icon(Icons.show_chart_rounded, color: Color(0xFF10B981), size: 20),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                NumberFormat.simpleCurrency(locale: 'pt_BR').format(totalSimulado),
                style: GoogleFonts.montserrat(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: -1),
              ),
            ],
          ),
        );
      }
    );
  }

  Widget _buildAdminDashboard(BuildContext context, FinanceiroService service) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          Text('CUSTO POR OBRA', style: GoogleFonts.inter(fontWeight: FontWeight.w900, fontSize: 11, color: const Color(0xFF94A3B8), letterSpacing: 1)),
          const SizedBox(height: 16),
          StreamBuilder<List<LocalObra>>(
            stream: service.getLocais(),
            builder: (context, snapshot) {
              final locais = snapshot.data ?? [];
              return SizedBox(
                height: 110,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: locais.length,
                  itemBuilder: (context, index) {
                    final obra = locais[index];
                    return Container(
                      width: 170,
                      margin: const EdgeInsets.only(right: 16),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('OBRA ${obra.nome}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: Color(0xFF1E293B))),
                          const Spacer(),
                          Text('R\$ 0,00', style: GoogleFonts.montserrat(color: const Color(0xFF3B82F6), fontWeight: FontWeight.w900, fontSize: 18)),
                        ],
                      ),
                    );
                  },
                ),
              );
            }
          ),
        ],
      ),
    );
  }

  Widget _buildAddActions(BuildContext context) {
    return Row(
      children: [
        _buildMiniAddButton(context, Icons.construction_rounded, const Color(0xFF3B82F6), const CadastroObraPage()),
        const SizedBox(width: 8),
        _buildMiniAddButton(context, Icons.person_add_rounded, const Color(0xFF10B981), const CadastroColaboradorPage()),
      ],
    );
  }

  Widget _buildMiniAddButton(BuildContext context, IconData icon, Color color, Widget page) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => page)),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: color, size: 20),
      ),
    );
  }

  Widget _buildLancamentosList(FinanceiroService service, DateTime hoje) {
    return StreamBuilder<List<Lancamento>>(
      stream: service.getLancamentosDoDia(hoje),
      builder: (context, snapshot) {
        final lancamentos = snapshot.data ?? [];
        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final l = lancamentos[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: l.isFechado ? const Color(0xFFFEF2F2) : const Color(0xFFF0FDF4),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(l.isFechado ? Icons.lock_rounded : Icons.bolt_rounded, 
                             color: l.isFechado ? const Color(0xFFEF4444) : const Color(0xFF10B981), size: 16),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.colaboradorId.toUpperCase(), style: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 13, letterSpacing: 0.5)),
                            Text('OBRA ${l.localId} • ${l.horasExtras}H EXTRAS', style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      if (l.horasExtras > 4) 
                        const Icon(Icons.warning_rounded, color: Colors.orange, size: 18),
                    ],
                  ),
                );
              },
              childCount: lancamentos.length,
            ),
          ),
        );
      },
    );
  }

  Widget _buildFABs(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          if (perfil == Perfil.lider)
            Expanded(
              child: FloatingActionButton.extended(
                heroTag: 'fechar',
                onPressed: () => _confirmarFechamento(context),
                label: const Text('FECHAR FOLHA', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1)),
                icon: const Icon(Icons.verified_rounded),
                backgroundColor: const Color(0xFFF59E0B),
                foregroundColor: Colors.white,
              ),
            ),
          if (perfil == Perfil.lider) const SizedBox(width: 16),
          Expanded(
            child: FloatingActionButton.extended(
              heroTag: 'acao',
              onPressed: () => perfil == Perfil.admin ? _gerarRelatorio(context) : Navigator.push(context, MaterialPageRoute(builder: (context) => LancamentoPage(perfil: perfil))),
              label: Text(perfil == Perfil.admin ? 'EMITIR PDF' : 'LANÇAMENTO', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1)),
              icon: Icon(perfil == Perfil.admin ? Icons.description_rounded : Icons.bolt_rounded),
              backgroundColor: const Color(0xFF2563EB), 
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  void _gerarRelatorio(BuildContext context) async {
    final service = FinanceiroService();
    final lancamentos = await service.getLancamentosAbertos();
    List<Colaborador> colaboradores = [];
    await service.getColaboradores().first.then((list) => colaboradores = list);
    if (context.mounted) await RelatorioPDF.gerarECompartilhar(lancamentos, colaboradores);
  }

  void _confirmarFechamento(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: const Color(0xFF0F172A),
        title: const Text('Auditar e Fechar?', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text('Os dados do período serão congelados para o pagamento.', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCELAR', style: TextStyle(color: Colors.white38))),
          ElevatedButton(
            onPressed: () async {
              await FinanceiroService().encerrarFolha();
              if (context.mounted) {
                Navigator.pop(context);
                _gerarRelatorio(context);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF59E0B), foregroundColor: Colors.white),
            child: const Text('FECHAR AGORA'),
          ),
        ],
      ),
    );
  }
}
