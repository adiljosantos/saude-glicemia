import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('glicemia.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE glicemia (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        data TEXT NOT NULL,
        hora TEXT NOT NULL,
        valor REAL NOT NULL
      )
    ''');
  }

  Future<int> insertMedicao(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('glicemia', row);
  }

  // Corrigido: Agora este método retorna a lista real
  Future<List<Map<String, dynamic>>> queryAllMedicoes() async {
    final db = await instance.database;
    
    // Para ordenar por data (dd/MM/yyyy) em SQL, o ideal seria armazenar como YYYY-MM-DD.
    // Como está dd/MM/yyyy, vamos buscar tudo e ordenar no Dart ou ordenar pelo ID (assumindo inserção cronológica).
    return await db.query('glicemia', orderBy: 'id ASC'); 
  }


Future<int> updateMedicao(Map<String, dynamic> row) async {
  Database db = await instance.database;
  
  // Criamos uma cópia para remover o ID, pois não podemos atualizar a Primary Key
  Map<String, dynamic> valoresParaAtualizar = Map.from(row);
  int id = valoresParaAtualizar.remove('id');
  
  return await db.update(
    'glicemia', // Nome correto da sua tabela
    valoresParaAtualizar, 
    where: 'id = ?', 
    whereArgs: [id],
  );
}

Future<int> deleteMedicao(int id) async {
  final db = await instance.database;
  return await db.delete(
    'glicemia',
    where: 'id = ?',
    whereArgs: [id],
  );
}
}