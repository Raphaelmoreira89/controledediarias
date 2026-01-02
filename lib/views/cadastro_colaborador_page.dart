import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/colaborador.dart';
import '../models/local_obra.dart';
import '../services/financeiro_service.dart';

class CadastroColaboradorPage extends StatefulWidget {
  const CadastroColaboradorPage({super.key});

  @override
  State<CadastroColaboradorPage> createState() => _CadastroColaboradorPageState();
}

class _CadastroColaboradorPageState extends State<CadastroColaboradorPage> {
  final _service = FinanceiroService();
  final _nomeController = TextEditingController();
  final _valorBaseController = TextEditingController();
  final _chavePixController = TextEditingController();
  final _telefoneController = TextEditingController();
  final _cpfController = TextEditingController();
  RegimeTrabalho _regime = RegimeTrabalho.diarista;
  
  // Agora usamos uma lista para múltiplas obras
  final List<String> _obrasSelecionadas = [];

  void _salvar() async {
    if (_nomeController.text.isEmpty || _obrasSelecionadas.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nome e ao menos uma Obra são obrigatórios'), backgroundColor: Colors.red),
      );
      return;
    }

    final novo = Colaborador(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      nome: _nomeController.text,
      regime: _regime,
      valorBase: double.tryParse(_valorBaseController.text) ?? 0.0,
      chavePix: _chavePixController.text,
      telefone: _telefoneController.text,
      cpf: _cpfController.text,
      locaisAtribuidos: _obrasSelecionadas,
    );

    await _service.salvarColaborador(novo);
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Colaborador cadastrado com sucesso!'), backgroundColor: Color(0xFF10B981)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('NOVO COLABORADOR')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Informações Pessoais', style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFF1E293B))),
            const SizedBox(height: 20),
            TextField(controller: _nomeController, decoration: const InputDecoration(labelText: 'Nome Completo', prefixIcon: Icon(Icons.person_outline_rounded))),
            const SizedBox(height: 16),
            TextField(controller: _cpfController, decoration: const InputDecoration(labelText: 'CPF', prefixIcon: Icon(Icons.badge_outlined)), keyboardType: TextInputType.number),
            const SizedBox(height: 16),
            TextField(controller: _telefoneController, decoration: const InputDecoration(labelText: 'Telefone / WhatsApp', prefixIcon: Icon(Icons.phone_android_rounded)), keyboardType: TextInputType.phone),
            const SizedBox(height: 16),
            TextField(controller: _chavePixController, decoration: const InputDecoration(labelText: 'Chave PIX', prefixIcon: Icon(Icons.pix_rounded))),
            const SizedBox(height: 32),
            
            Text('Obras Atribuídas', style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFF1E293B))),
            const SizedBox(height: 12),
            StreamBuilder<List<LocalObra>>(
              stream: _service.getLocais(),
              builder: (context, snapshot) {
                final locais = snapshot.data ?? [];
                return Wrap(
                  spacing: 8,
                  children: locais.map((obra) {
                    final isSelected = _obrasSelecionadas.contains(obra.nome);
                    return FilterChip(
                      label: Text('Obra ${obra.nome}'),
                      selected: isSelected,
                      selectedColor: const Color(0xFF2563EB).withOpacity(0.2),
                      checkmarkColor: const Color(0xFF2563EB),
                      onSelected: (bool selected) {
                        setState(() {
                          if (selected) {
                            _obrasSelecionadas.add(obra.nome);
                          } else {
                            _obrasSelecionadas.remove(obra.nome);
                          }
                        });
                      },
                    );
                  }).toList(),
                );
              },
            ),
            
            const SizedBox(height: 32),
            Text('Contrato', style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFF1E293B))),
            const SizedBox(height: 20),
            DropdownButtonFormField<RegimeTrabalho>(
              value: _regime,
              decoration: const InputDecoration(labelText: 'Regime', prefixIcon: Icon(Icons.assignment_ind_outlined)),
              items: RegimeTrabalho.values.map((r) => DropdownMenuItem(value: r, child: Text(r.name.toUpperCase()))).toList(),
              onChanged: (val) => setState(() => _regime = val!),
            ),
            const SizedBox(height: 16),
            TextField(controller: _valorBaseController, decoration: const InputDecoration(labelText: 'Valor Base', prefixIcon: Icon(Icons.payments_outlined)), keyboardType: TextInputType.number),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _salvar,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                child: const Text('SALVAR CADASTRO', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }
}
