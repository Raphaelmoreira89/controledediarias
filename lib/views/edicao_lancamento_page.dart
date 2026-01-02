import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/lancamento.dart';
import '../services/financeiro_service.dart';

class EdicaoLancamentoPage extends StatefulWidget {
  final Lancamento lancamento;
  const EdicaoLancamentoPage({super.key, required this.lancamento});

  @override
  State<EdicaoLancamentoPage> createState() => _EdicaoLancamentoPageState();
}

class _EdicaoLancamentoPageState extends State<EdicaoLancamentoPage> {
  final _service = FinanceiroService();
  late TextEditingController _horasExtrasController;
  late TextEditingController _valesController;
  late bool _isFeriado;

  @override
  void initState() {
    super.initState();
    _horasExtrasController = TextEditingController(text: widget.lancamento.horasExtras.toString());
    _valesController = TextEditingController(text: widget.lancamento.vales.toString());
    _isFeriado = widget.lancamento.isFeriado;
  }

  void _salvar() async {
    final lancamentoEditado = Lancamento(
      id: widget.lancamento.id,
      colaboradorId: widget.lancamento.colaboradorId,
      lancadorId: widget.lancamento.lancadorId, // Mantém o lançador original
      data: widget.lancamento.data,
      horasNormais: widget.lancamento.horasNormais,
      horasExtras: double.tryParse(_horasExtrasController.text) ?? 0.0,
      vales: double.tryParse(_valesController.text) ?? 0.0,
      isFeriado: _isFeriado,
      localId: widget.lancamento.localId,
      isFechado: widget.lancamento.isFechado,
    );

    await _service.salvarLancamento(lancamentoEditado);
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lançamento atualizado!'), backgroundColor: Color(0xFF10B981)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('EDITAR LANÇAMENTO')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Colaborador: ${widget.lancamento.colaboradorId}', 
              style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 24),
            TextField(
              controller: _horasExtrasController,
              decoration: const InputDecoration(labelText: 'Horas Extras', prefixIcon: Icon(Icons.more_time_rounded)),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _valesController,
              decoration: const InputDecoration(labelText: 'Vales (R\$)', prefixIcon: Icon(Icons.money_off_rounded)),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 24),
            SwitchListTile(
              title: const Text('Feriado'),
              value: _isFeriado,
              onChanged: (val) => setState(() => _isFeriado = val),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _salvar,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F172A), foregroundColor: Colors.white),
                child: const Text('ATUALIZAR'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
