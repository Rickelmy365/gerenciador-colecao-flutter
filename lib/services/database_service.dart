// lib/services/database_service.dart

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/item_colecao.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'colecao_pessoal.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTables,
    );
  }

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE itens (
        id TEXT PRIMARY KEY,
        nome TEXT NOT NULL,
        categoria TEXT NOT NULL,
        descricao TEXT,
        status INTEGER NOT NULL DEFAULT 0,
        raridade INTEGER NOT NULL DEFAULT 0,
        conservacao INTEGER NOT NULL DEFAULT 2,
        valorPago REAL,
        valorEstimado REAL,
        localizacao TEXT,
        imagemPath TEXT,
        dataCadastro TEXT NOT NULL,
        dataAquisicao TEXT,
        repetido INTEGER NOT NULL DEFAULT 0,
        observacoes TEXT,
        empresadoPara TEXT
      )
    ''');
  }

  // CREATE
  Future<void> inserirItem(ItemColecao item) async {
    final db = await database;
    await db.insert(
      'itens',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // READ ALL
  Future<List<ItemColecao>> listarItens() async {
    final db = await database;
    final maps = await db.query('itens', orderBy: 'dataCadastro DESC');
    return maps.map((m) => ItemColecao.fromMap(m)).toList();
  }

  // READ por ID
  Future<ItemColecao?> buscarItemPorId(String id) async {
    final db = await database;
    final maps = await db.query('itens', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return ItemColecao.fromMap(maps.first);
  }

  // READ com filtros
  Future<List<ItemColecao>> buscarItens({
    String? nome,
    String? categoria,
    StatusItem? status,
    RaridadeItem? raridade,
  }) async {
    final db = await database;
    final conditions = <String>[];
    final args = <dynamic>[];

    if (nome != null && nome.isNotEmpty) {
      conditions.add('nome LIKE ?');
      args.add('%$nome%');
    }
    if (categoria != null && categoria.isNotEmpty) {
      conditions.add('categoria = ?');
      args.add(categoria);
    }
    if (status != null) {
      conditions.add('status = ?');
      args.add(status.index);
    }
    if (raridade != null) {
      conditions.add('raridade = ?');
      args.add(raridade.index);
    }

    final where = conditions.isEmpty ? null : conditions.join(' AND ');
    final maps = await db.query(
      'itens',
      where: where,
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'dataCadastro DESC',
    );
    return maps.map((m) => ItemColecao.fromMap(m)).toList();
  }

  // UPDATE
  Future<void> atualizarItem(ItemColecao item) async {
    final db = await database;
    await db.update(
      'itens',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  // DELETE
  Future<void> excluirItem(String id) async {
    final db = await database;
    await db.delete('itens', where: 'id = ?', whereArgs: [id]);
  }

  // ESTATÍSTICAS
  Future<Map<String, dynamic>> obterEstatisticas() async {
    final db = await database;

    final total = Sqflite.firstIntValue(
        await db.rawQuery('SELECT COUNT(*) FROM itens'));

    final naColecao = Sqflite.firstIntValue(await db.rawQuery(
        'SELECT COUNT(*) FROM itens WHERE status = ?', [StatusItem.colecao.index]));

    final listaDesejos = Sqflite.firstIntValue(await db.rawQuery(
        'SELECT COUNT(*) FROM itens WHERE status = ?', [StatusItem.listaDesejos.index]));

    final emprestados = Sqflite.firstIntValue(await db.rawQuery(
        'SELECT COUNT(*) FROM itens WHERE status = ?', [StatusItem.emprestado.index]));

    final repetidos = Sqflite.firstIntValue(
        await db.rawQuery('SELECT COUNT(*) FROM itens WHERE repetido = 1'));

    final valorPagoResult = await db.rawQuery(
        'SELECT SUM(valorPago) as total FROM itens WHERE status = ?',
        [StatusItem.colecao.index]);
    final valorPagoTotal =
        (valorPagoResult.first['total'] as num?)?.toDouble() ?? 0.0;

    final valorEstimadoResult = await db.rawQuery(
        'SELECT SUM(valorEstimado) as total FROM itens WHERE status = ?',
        [StatusItem.colecao.index]);
    final valorEstimadoTotal =
        (valorEstimadoResult.first['total'] as num?)?.toDouble() ?? 0.0;

    final categorias = await db.rawQuery(
        'SELECT categoria, COUNT(*) as qtd FROM itens GROUP BY categoria ORDER BY qtd DESC');

    return {
      'total': total ?? 0,
      'naColecao': naColecao ?? 0,
      'listaDesejos': listaDesejos ?? 0,
      'emprestados': emprestados ?? 0,
      'repetidos': repetidos ?? 0,
      'valorPagoTotal': valorPagoTotal,
      'valorEstimadoTotal': valorEstimadoTotal,
      'categorias': categorias,
    };
  }

  // Categorias únicas cadastradas
  Future<List<String>> listarCategorias() async {
    final db = await database;
    final result = await db.rawQuery(
        'SELECT DISTINCT categoria FROM itens ORDER BY categoria ASC');
    return result.map((r) => r['categoria'] as String).toList();
  }
}
