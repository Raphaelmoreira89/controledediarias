import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/local_obra.dart';
import '../services/financeiro_service.dart';

class CadastroObraPage extends StatefulWidget {
  const CadastroObraPage({super.key});

  @override
  State<CadastroObraPage> createState() => _CadastroObraPageState();
}

class _CadastroObraPageState extends State<CadastroObraPage> {
  final _numeroObraController = TextEditingController();
  final _enderecoController = TextEditingController();
  final _responsavelController = TextEditingController();

  void _salvar() async {
    if (_numeroObraController.text.isEmpty) return;

    final nova = LocalObra(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      nome: _numeroObraController.text, // Número da obra
      endereco: _enderecoController.text,
      responsavel: _responsavelController.text,
    );

    await FinanceiroService().salvarLocal(nova);
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Obra cadastrada com sucesso!'),
          backgroundColor: Color(0xFF10B981),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('NOVA OBRA')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dados da Obra', 
              style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFF1E293B))),
            const SizedBox(height: 24),
            TextField(
              controller: _numeroObraController,
              decoration: const InputDecoration(
                labelText: 'Número da Obra', 
                prefixIcon: Icon(Icons.numbers_rounded),
                hintText: 'Ex: 1045'
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _enderecoController,
              decoration: const InputDecoration(
                labelText: 'Endereço Completo', 
                prefixIcon: Icon(Icons.location_on_outlined)
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _responsavelController,
              decoration: const InputDecoration(
                labelText: 'Responsável', 
                prefixIcon: Icon(Icons.person_pin_rounded)
              ),
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _salvar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E293B),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text('SALVAR OBRA', 
                  style: GoogleFonts.inter(fontWeight: FontWeight.bold, letterSpacing: 1)),
              ),
            )
          ],
        ),
      ),
    );
  }
}
