import '../../domain/entities/garcom.dart';
import '../../domain/repositories/i_repositories.dart';
import '../datasources/sqlite_helper.dart';

class SqliteGarcomRepository implements IGarcomRepository {
  final SqliteHelper _helper;

  SqliteGarcomRepository(this._helper);

  @override
  Future<List<Garcom>> listarTodos() async {
    final db = await _helper.db;
    final List<Map<String, dynamic>> maps = await db.query('garcons');
    return List.generate(maps.length, (i) {
      return Garcom(
        id: maps[i]['id'],
        nome: maps[i]['nome'],
        codigo: maps[i]['codigo'],
      );
    });
  }

  @override
  Future<void> adicionar(Garcom garcom) async {
    final db = await _helper.db;
    await db.insert('garcons', garcom.toMap());
  }

  @override
  Future<void> remover(String id) async {
    final db = await _helper.db;
    await db.delete('garcons', where: 'id = ?', whereArgs: [id]);
  }
}
