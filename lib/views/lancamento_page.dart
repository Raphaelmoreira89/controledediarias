import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/colaborador.dart';
import '../models/lancamento.dart';
import '../services/financeiro_service.dart';
import 'login_page.dart';

class LancamentoPage extends StatefulWidget {
  final Perfil perfil;
  const LancamentoPage({super.key, required this.perfil});

  @override
  State<LancamentoPage> createState() => _LancamentoPageState();
}

class _LancamentoPageState extends State<LancamentoPage> {
  final _service = FinanceiroService();
  Colaborador? _colaboradorSelecionado;
  String? _obraSelecionada;
  final _horasExtrasController = TextEditingController();
  final _valesController = TextEditingController();
  bool _isFeriado = false;

  void _salvar() async {
    if (_colaboradorSelecionado == null || _obraSelecionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione o colaborador e a obra'), backgroundColor: Colors.red),
      );
      return;
    }

    final lancamento = Lancamento(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      colaboradorId: _colaboradorSelecionado!.nome,
      lancadorId: widget.perfil.name.toUpperCase(),
      data: DateTime.now(),
      horasExtras: double.tryParse(_horasExtrasController.text) ?? 0.0,
      vales: double.tryParse(_valesController.text) ?? 0.0,
      isFeriado: _isFeriado,
      localId: _obraSelecionada!,
    );

    await _service.salvarLancamento(lancamento);
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Registrado na Obra $_obraSelecionada para ${_colaboradorSelecionado!.nome}'),
          backgroundColor: const Color(0xFF10B981),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('NOVO LANÇAMENTO')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('1. Selecione o Colaborador', style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 14, color: const Color(0xFF64748B))),
            const SizedBox(height: 8),
            StreamBuilder<List<Colaborador>>(
              stream: _service.getColaboradores(),
              builder: (context, snapshot) {
                final colaboradores = snapshot.data ?? [];
                return DropdownButtonFormField<Colaborador>(
                  hint: const Text('Buscar funcionário...'),
                  value: _colaboradorSelecionado,
                  items: colaboradores.map((c) => DropdownMenuItem(value: c, child: Text(c.nome))).toList(),
                  onChanged: (val) {
                    setState(() {
                      _colaboradorSelecionado = val;
                      _obraSelecionada = null; // Reseta a obra ao trocar de colaborador
                    });
                  },
                );
              },
            ),
            
            const SizedBox(height: 24),
            Text('2. Em qual obra ele trabalhou hoje?', style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 14, color: const Color(0xFF64748B))),
            const SizedBox(height: 12),
            if (_colaboradorSelecionado == null)
              const Text('Selecione um colaborador primeiro', style: TextStyle(color: Colors.grey, fontSize: 12))
            else
              Wrap(
                spacing: 8,
                children: _colaboradorSelecionado!.locaisAtribuidos.map((obraNum) {
                  final isSelected = _obraSelecionada == obraNum;
                  return ChoiceChip(
                    label: Text('Obra $obraNum'),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() => _obraSelecionada = selected ? obraNum : null);
                    },
                  );
                }).toList(),
              ),

            const SizedBox(height: 32),
            Text('3. Dados da Jornada', style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 14, color: const Color(0xFF64748B))),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: TextField(controller: _horasExtrasController, decoration: const InputDecoration(labelText: 'H. Extras'), keyboardType: TextInputType.number)),
                const SizedBox(width: 16),
                Expanded(child: TextField(controller: _valesController, decoration: const InputDecoration(labelText: 'Vales (R\$)'), keyboardType: TextInputType.number)),
              ],
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Feriado?'),
              value: _isFeriado,
              onChanged: (val) => setState(() => _isFeriado = val),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _salvar,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E293B), foregroundColor: Colors.white),
                child: const Text('CONFIRMAR LANÇAMENTO'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
