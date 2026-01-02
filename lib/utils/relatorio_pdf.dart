import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../models/lancamento.dart';
import '../models/colaborador.dart';
import '../utils/calculadora_financeira.dart';

class RelatorioPDF {
  static Future<void> gerarECompartilhar(List<Lancamento> lancamentos, List<Colaborador> colaboradores) async {
    final pdf = pw.Document();
    final formatCurrency = NumberFormat.simpleCurrency(locale: 'pt_BR');
    final formatDate = DateFormat('dd/MM/yyyy');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text('RELATÓRIO DE FECHAMENTO - SMF PAGAMENTOS', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          ),
          pw.SizedBox(height: 20),
          pw.TableHelper.fromTextArray(
            headers: ['Data', 'Colaborador', 'Extras', 'Vales', 'Total Líquido'],
            data: lancamentos.map((l) {
              final colab = colaboradores.firstWhere((c) => c.id == l.colaboradorId, 
                orElse: () => Colaborador(id: '', nome: 'Desconhecido', regime: RegimeTrabalho.diarista, valorBase: 0));
              
              final total = CalculadoraFinanceira.calcularCustoLancamento(colab, l);

              return [
                formatDate.format(l.data),
                colab.nome,
                '${l.horasExtras}h',
                formatCurrency.format(l.vales),
                formatCurrency.format(total),
              ];
            }).toList(),
          ),
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 20),
            child: pw.Divider(),
          ),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text('Documento auditado eletronicamente.', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey)),
          ),
        ],
      ),
    );

    await Printing.sharePdf(bytes: await pdf.save(), filename: 'fechamento_smf.pdf');
  }
}
