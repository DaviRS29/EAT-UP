import '../../domain/entities/produto.dart';
import '../../domain/repositories/i_repositories.dart';
import '../datasources/sqlite_helper.dart';

class SqliteProdutoRepository implements IProdutoRepository {
  final SqliteHelper _helper;

  SqliteProdutoRepository(this._helper);

  @override
  Future<List<Produto>> listarTodos() async {
    final db = await _helper.db;
    final List<Map<String, dynamic>> maps = await db.query('produtos');
    return List.generate(maps.length, (i) => Produto.fromMap(maps[i]));
  }

  @override
  Future<void> adicionar(Produto produto) async {
    final db = await _helper.db;
    await db.insert('produtos', produto.toMap());
  }

  @override
  Future<void> atualizar(Produto produto) async {
    final db = await _helper.db;
    await db.update(
      'produtos',
      produto.toMap(),
      where: 'id = ?',
      whereArgs: [produto.id],
    );
  }

  @override
  Future<void> remover(String id) async {
    final db = await _helper.db;
    await db.delete(
      'produtos',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
