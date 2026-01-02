import '../models/colaborador.dart';
import '../models/lancamento.dart';

class CalculadoraFinanceira {
  /// Calcula o valor da hora normal baseada no regime de trabalho
  static double calcularValorHoraBase(Colaborador colaborador) {
    if (colaborador.regime == RegimeTrabalho.clt) {
      // Para CLT, assume-se padrão de 220 horas mensais
      return colaborador.valorBase / 220;
    } else if (colaborador.regime == RegimeTrabalho.diarista) {
      // Para Diarista, assume-se jornada de 8 horas
      return colaborador.valorBase / 8;
    }
    return 0.0;
  }

  /// Retorna o percentual de acréscimo de acordo com o dia e feriado
  /// Segunda a Sexta: +50% (1.5)
  /// Sábado: +70% (1.7)
  /// Domingo/Feriado: +100% (2.0)
  static double obterMultiplicador(DateTime data, bool isFeriado) {
    if (isFeriado || data.weekday == DateTime.sunday) {
      return 2.0; // +100%
    }
    if (data.weekday == DateTime.saturday) {
      return 1.7; // +70%
    }
    return 1.5; // +50%
  }

  /// Calcula o custo total de um lançamento específico
  static double calcularCustoLancamento(Colaborador colaborador, Lancamento lancamento) {
    double valorHoraBase = calcularValorHoraBase(colaborador);
    double multiplicador = obterMultiplicador(lancamento.data, lancamento.isFeriado);

    // Valor das horas normais (se for diarista, a base já é o dia, se for CLT é por hora)
    double custoBase = 0.0;
    if (colaborador.regime == RegimeTrabalho.diarista) {
      custoBase = colaborador.valorBase;
    } else {
      custoBase = valorHoraBase * lancamento.horasNormais;
    }

    // Valor das horas extras
    double custoExtras = (valorHoraBase * multiplicador) * lancamento.horasExtras;

    // Total = Base + Extras - Vales (Adiantamentos)
    return custoBase + custoExtras - lancamento.vales;
  }
}
