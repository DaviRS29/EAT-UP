import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path_provider/path_provider.dart';

class SqliteHelper {
  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    if (Platform.isWindows || Platform.isLinux) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, "eatup.db");

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE produtos (
            id TEXT PRIMARY KEY,
            nome TEXT,
            preco REAL,
            categoria TEXT,
            descricao TEXT,
            imagem TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE garcons (
            id TEXT PRIMARY KEY,
            nome TEXT,
            codigo TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE comandas (
            numeroMesa INTEGER PRIMARY KEY,
            estaAberta INTEGER,
            garcomId TEXT,
            FOREIGN KEY (garcomId) REFERENCES garcons (id)
          )
        ''');
        await db.execute('''
          CREATE TABLE itens_pedido (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            numeroMesa INTEGER,
            produtoId TEXT,
            quantidade INTEGER,
            FOREIGN KEY (numeroMesa) REFERENCES comandas (numeroMesa),
            FOREIGN KEY (produtoId) REFERENCES produtos (id)
          )
        ''');
      },
    );
  }
}
