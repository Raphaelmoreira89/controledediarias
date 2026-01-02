# 🏗️ - Sistema de Pagamentos & Auditoria de Obras

> **Sistema Integrado de Gestão de Equipes e Custos**

O **SMF (Sistema de Monitoramento Financeiro)** é uma aplicação mobile desenvolvida em **Flutter** para resolver o problema de apontamento de horas, cálculo de pagamentos e auditoria em canteiros de obras. O sistema substitui as planilhas de papel por um banco de dados local robusto, garantindo integridade nos cálculos de horas extras e adiantamentos.

---

## 📱 Funcionalidades Principais

### 1. Gestão de Apontamentos (Diário de Obras)
- Registro diário de presença por colaborador.
- **Cálculo Automático de Horas Extras:**
  - Dias úteis: +50%
  - Sábados: +70%
  - Domingos e Feriados: +100%
- Lançamento de Vales/Adiantamentos.

### 2. Regras de Negócio Flexíveis
- Suporte a múltiplos regimes de trabalho:
  - **CLT:** Baseado em carga horária mensal (220h).
  - **Diarista:** Valor fixo por dia trabalhado.
  - **Empreitada:** Pagamentos por entrega.

### 3. Auditoria e Segurança
- **Rastreabilidade:** O sistema grava quem fez o lançamento (Admin, Líder de Campo ou Comum).
- **Logs de Auditoria:** Histórico imutável de registros para conferência futura.
- **Perfis de Acesso:**
  - 🛡️ **Admin:** Acesso total e fechamento de folha.
  - 👷 **Líder:** Apenas lançamentos de campo.
  - 📝 **Comum:** Visualização restrita.

### 4. Banco de Dados & Persistência
- **SQLite (sqflite):** Todos os dados são salvos localmente no dispositivo.
- **Seed Automático:** O app já inicia com dados de demonstração (obras, colaboradores e histórico de 7 dias) para facilitar testes e apresentação.

---

## 🛠️ Tecnologias Utilizadas

- **Linguagem:** Dart 3.0+
- **Framework:** Flutter
- **Banco de Dados:** SQLite (`sqflite`)
- **Gerenciamento de Estado:** Provider / Singleton Pattern
- **UI/UX:** Google Fonts (`Inter`, `Montserrat`), Material Design 3
- **Utilitários:** `intl` (Formatação de datas e moedas), `path_provider`

---

## 📂 Estrutura do Projeto

```
lib/
├── models/          # Classes de dados (Colaborador, Lancamento, LocalObra)
├── services/        # Lógica de Banco de Dados (FinanceiroService)
├── utils/           # Regras de cálculo (CalculadoraFinanceira)
├── views/           # Telas (Login, Dashboard, Lançamentos, Histórico)
└── main.dart        # Ponto de entrada
```

---

## 🚀 Como Rodar o Projeto

### Pré-requisitos
- Flutter SDK instalado.
- Emulador Android/iOS ou dispositivo físico.

### Passo a Passo

1. **Clone o repositório:**
   ```bash
   git clone https://github.com/seu-usuario/smf_pg.git
   cd smf_pg
   ```

2. **Instale as dependências:**
   ```bash
   flutter pub get
   ```

3. **Execute o aplicativo:**
   ```bash
   flutter run
   ```

> **Nota:** Na primeira execução, o sistema irá gerar automaticamente um banco de dados com dados fictícios (Colaboradores: Carlos, Ana, Roberto... e Obras: 101, 102...) para que você possa testar os gráficos e listas imediatamente.

---

## 📸 Capturas de Tela (Conceito)

| Login | Dashboard | Lançamento | Histórico |
|:---:|:---:|:---:|:---:|
| *Tela de Login com perfis* | *Visão geral de custos* | *Registro de horas e vales* | *Linha do tempo financeira* |

---

**Desenvolvido com 💙 por CMdesenvolvimento**
