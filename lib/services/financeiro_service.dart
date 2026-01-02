import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/colaborador.dart';
import '../models/lancamento.dart';
import '../models/local_obra.dart';

class FinanceiroService {
  static final FinanceiroService _instance = FinanceiroService._internal();
  factory FinanceiroService() => _instance;
  FinanceiroService._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'financeiro_v1.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // Tabela Colaboradores
        await db.execute('''
          CREATE TABLE colaboradores(
            id TEXT PRIMARY KEY,
            nome TEXT,
            regime TEXT,
            valorBase REAL,
            chavePix TEXT,
            telefone TEXT,
            cpf TEXT,
            locaisAtribuidos TEXT
          )
        ''');

        // Tabela Locais
        await db.execute('''
          CREATE TABLE locais(
            id TEXT PRIMARY KEY,
            nome TEXT,
            endereco TEXT,
            responsavel TEXT
          )
        ''');

        // Tabela Lançamentos
        await db.execute('''
          CREATE TABLE lancamentos(
            id TEXT PRIMARY KEY,
            colaboradorId TEXT,
            lancadorId TEXT,
            data INTEGER,
            horasNormais REAL,
            horasExtras REAL,
            vales REAL,
            isFeriado INTEGER,
            localId TEXT,
            isFechado INTEGER
          )
        ''');

        // Seed (Dados Iniciais)
        await _seedData(db);
      },
    );
  }

  Future<void> _seedData(Database db) async {
    final batch = db.batch();

    // --- 1. Colaboradores (Equipe Diversa e Realista) ---
    final colaboradores = [
      Colaborador(id: '1', nome: 'Carlos Mendes', regime: RegimeTrabalho.clt, valorBase: 4500, locaisAtribuidos: ['101', '102'], telefone: '(11) 99999-0001', cpf: '123.456.789-00'),
      Colaborador(id: '2', nome: 'Ana Pereira', regime: RegimeTrabalho.clt, valorBase: 6000, locaisAtribuidos: ['101', '103'], telefone: '(11) 98888-0002', cpf: '234.567.890-11'),
      Colaborador(id: '3', nome: 'Roberto Souza', regime: RegimeTrabalho.diarista, valorBase: 250, locaisAtribuidos: ['101'], telefone: '(11) 97777-0003'),
      Colaborador(id: '4', nome: 'Marcos Oliveira', regime: RegimeTrabalho.diarista, valorBase: 150, locaisAtribuidos: ['101', '102'], telefone: '(11) 96666-0004'),
      Colaborador(id: '5', nome: 'Equipe Pintura', regime: RegimeTrabalho.empreitada, valorBase: 12000, locaisAtribuidos: ['103']),
      Colaborador(id: '6', nome: 'Julia Costa', regime: RegimeTrabalho.clt, valorBase: 3200, locaisAtribuidos: ['102'], telefone: '(11) 95555-0006'),
      Colaborador(id: '7', nome: 'Pedro Santos', regime: RegimeTrabalho.diarista, valorBase: 180, locaisAtribuidos: ['104'], telefone: '(11) 94444-0007'),
    ];

    for (var c in colaboradores) {
      batch.insert('colaboradores', _colaboradorToMap(c));
    }

    // --- 2. Locais (Obras Realistas) ---
    final locais = [
      LocalObra(id: '101', nome: '101', endereco: 'Residencial Vila Verde, Bloco A', responsavel: 'Eng. Ana'),
      LocalObra(id: '102', nome: '102', endereco: 'Edifício Horizon - Centro', responsavel: 'Mestre Carlos'),
      LocalObra(id: '103', nome: '103', endereco: 'Reforma Shopping Plaza', responsavel: 'Eng. Ana'),
      LocalObra(id: '104', nome: '104', endereco: 'Galpão Industrial Zona Norte', responsavel: 'Eng. Pedro'),
    ];

    for (var l in locais) {
      batch.insert('locais', _localToMap(l));
    }

    // --- 3. Lançamentos (Histórico Automático de 7 Dias) ---
    final hoje = DateTime.now();
    final lancamentos = <Lancamento>[];
    
    // Loop para gerar dados retroativos
    for (int i = 0; i < 7; i++) {
      final data = hoje.subtract(Duration(days: i));
      final isHoje = i == 0;
      
      // Pula domingo se não for hoje (para realismo), mas mantem se for hoje para teste
      if (data.weekday == DateTime.sunday && !isHoje) continue;

      // Carlos (CLT) - Consistente, com horas extras ocasionais
      lancamentos.add(Lancamento(
        id: 'seed_carlos_$i', colaboradorId: 'Carlos Mendes', lancadorId: 'ADMIN', 
        data: data, horasNormais: 8, horasExtras: i == 2 ? 2 : 0, localId: '101', isFechado: !isHoje
      ));

      // Roberto (Diarista) - Faltou há 3 dias
      if (i != 3) {
        lancamentos.add(Lancamento(
          id: 'seed_roberto_$i', colaboradorId: 'Roberto Souza', lancadorId: 'LIDER_CAMPO', 
          data: data, horasNormais: 8, horasExtras: 0, localId: '101', isFechado: !isHoje
        ));
      }

      // Marcos (Diarista) - Pega vales frequentes
      lancamentos.add(Lancamento(
        id: 'seed_marcos_$i', colaboradorId: 'Marcos Oliveira', lancadorId: 'LIDER_CAMPO', 
        data: data, horasNormais: 8, horasExtras: 0, vales: i == 1 ? 50.0 : 0.0, localId: '102', isFechado: !isHoje
      ));

      // Equipe Pintura - Apenas alguns dias na semana
      if (i == 0 || i == 4) {
        lancamentos.add(Lancamento(
          id: 'seed_pintura_$i', colaboradorId: 'Equipe Pintura', lancadorId: 'ADMIN', 
          data: data, horasNormais: 0, horasExtras: 0, vales: i == 4 ? 2000.0 : 0.0, localId: '103', isFechado: !isHoje
        ));
      }
      
      // Julia (CLT) - Obra 102
      lancamentos.add(Lancamento(
        id: 'seed_julia_$i', colaboradorId: 'Julia Costa', lancadorId: 'ADMIN',
        data: data, horasNormais: 8, horasExtras: i == 1 ? 1.5 : 0, localId: '102', isFechado: !isHoje
      ));
    }

    for (var l in lancamentos) {
      batch.insert('lancamentos', _lancamentoToMap(l));
    }

    await batch.commit();
  }

  // --- Mappers Auxiliares ---
  Map<String, dynamic> _colaboradorToMap(Colaborador c) {
    return {
      'id': c.id,
      'nome': c.nome,
      'regime': c.regime.name,
      'valorBase': c.valorBase,
      'chavePix': c.chavePix,
      'telefone': c.telefone,
      'cpf': c.cpf,
      'locaisAtribuidos': jsonEncode(c.locaisAtribuidos ?? []),
    };
  }

  Map<String, dynamic> _localToMap(LocalObra l) => {
    'id': l.id,
    'nome': l.nome,
    'endereco': l.endereco,
    'responsavel': l.responsavel,
  };

  Map<String, dynamic> _lancamentoToMap(Lancamento l) => {
    'id': l.id,
    'colaboradorId': l.colaboradorId,
    'lancadorId': l.lancadorId,
    'data': l.data.millisecondsSinceEpoch,
    'horasNormais': l.horasNormais,
    'horasExtras': l.horasExtras,
    'vales': l.vales,
    'isFeriado': l.isFeriado ? 1 : 0,
    'localId': l.localId,
    'isFechado': l.isFechado ? 1 : 0,
  };

  // --- COLABORADORES ---
  Stream<List<Colaborador>> getColaboradores() async* {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('colaboradores');
    
    yield List.generate(maps.length, (i) {
      return Colaborador(
        id: maps[i]['id'],
        nome: maps[i]['nome'],
        regime: RegimeTrabalho.values.firstWhere((e) => e.name == maps[i]['regime'], orElse: () => RegimeTrabalho.diarista),
        valorBase: maps[i]['valorBase'],
        chavePix: maps[i]['chavePix'],
        telefone: maps[i]['telefone'],
        cpf: maps[i]['cpf'],
        locaisAtribuidos: maps[i]['locaisAtribuidos'] != null 
            ? List<String>.from(jsonDecode(maps[i]['locaisAtribuidos'])) 
            : [],
      );
    });
  }

  Future<void> salvarColaborador(Colaborador colaborador) async {
    final db = await database;
    await db.insert('colaboradores', _colaboradorToMap(colaborador), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // --- LOCAIS ---
  Stream<List<LocalObra>> getLocais() async* {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('locais');
    yield List.generate(maps.length, (i) {
      return LocalObra(
        id: maps[i]['id'],
        nome: maps[i]['nome'],
        endereco: maps[i]['endereco'],
        responsavel: maps[i]['responsavel'],
      );
    });
  }

  Future<void> salvarLocal(LocalObra local) async {
    final db = await database;
    await db.insert('locais', _localToMap(local), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // --- LANÇAMENTOS ---
  Future<void> salvarLancamento(Lancamento lancamento) async {
    final db = await database;
    await db.insert('lancamentos', _lancamentoToMap(lancamento), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Stream<List<Lancamento>> getAllLancamentos() async* {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('lancamentos', orderBy: 'data DESC');
    yield _mapToLancamentoList(maps);
  }

  Stream<List<Lancamento>> getLancamentosDoDia(DateTime data) async* {
    final db = await database;
    final start = DateTime(data.year, data.month, data.day).millisecondsSinceEpoch;
    final end = DateTime(data.year, data.month, data.day, 23, 59, 59).millisecondsSinceEpoch;
    
    final List<Map<String, dynamic>> maps = await db.query(
      'lancamentos',
      where: 'data >= ? AND data <= ?',
      whereArgs: [start, end],
    );
    yield _mapToLancamentoList(maps);
  }

  Future<List<Lancamento>> getLancamentosAbertos() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'lancamentos',
      where: 'isFechado = ?',
      whereArgs: [0],
    );
    return _mapToLancamentoList(maps);
  }

  Future<void> encerrarFolha() async {
    final db = await database;
    await db.update(
      'lancamentos',
      {'isFechado': 1},
      where: 'isFechado = ?',
      whereArgs: [0],
    );
  }

  List<Lancamento> _mapToLancamentoList(List<Map<String, dynamic>> maps) {
    return List.generate(maps.length, (i) {
      return Lancamento(
        id: maps[i]['id'],
        colaboradorId: maps[i]['colaboradorId'],
        lancadorId: maps[i]['lancadorId'],
        data: DateTime.fromMillisecondsSinceEpoch(maps[i]['data']),
        horasNormais: maps[i]['horasNormais'],
        horasExtras: maps[i]['horasExtras'],
        vales: maps[i]['vales'],
        isFeriado: maps[i]['isFeriado'] == 1,
        localId: maps[i]['localId'],
        isFechado: maps[i]['isFechado'] == 1,
      );
    });
  }
}
