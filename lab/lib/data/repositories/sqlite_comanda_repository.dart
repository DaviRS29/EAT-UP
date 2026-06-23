import 'package:sqflite/sqflite.dart';
import '../../domain/entities/comanda.dart';
import '../../domain/entities/garcom.dart';
import '../../domain/entities/item_pedido.dart';
import '../../domain/entities/produto.dart';
import '../../domain/repositories/i_repositories.dart';
import '../datasources/sqlite_helper.dart';

class SqliteComandaRepository implements IComandaRepository {
  final SqliteHelper _helper;

  SqliteComandaRepository(this._helper);

  @override
  Future<List<Comanda>> listarTodas() async {
    final db = await _helper.db;
    
    final List<Map<String, dynamic>> comandasMap = await db.query('comandas');
    List<Comanda> comandas = [];

    for (var cMap in comandasMap) {
      int numeroMesa = cMap['numeroMesa'];
      
      final List<Map<String, dynamic>> itensMap = await db.rawQuery('''
        SELECT i.quantidade, p.* 
        FROM itens_pedido i
        JOIN produtos p ON i.produtoId = p.id
        WHERE i.numeroMesa = ?
      ''', [numeroMesa]);

      List<ItemPedido> itens = itensMap.map((i) {
        return ItemPedido(
          produto: Produto.fromMap(i),
          quantidade: i['quantidade'],
        );
      }).toList();

      Garcom? garcom;
      if (cMap['garcomId'] != null) {
        final List<Map<String, dynamic>> gMap = await db.query(
          'garcons', 
          where: 'id = ?', 
          whereArgs: [cMap['garcomId']]
        );
        if (gMap.isNotEmpty) {
          garcom = Garcom(
            id: gMap[0]['id'],
            nome: gMap[0]['nome'],
            codigo: gMap[0]['codigo'],
          );
        }
      }

      comandas.add(Comanda(
        numeroMesa: numeroMesa,
        itens: itens,
        estaAberta: cMap['estaAberta'] == 1,
        garcom: garcom,
      ));
    }
    
    comandas.sort((a, b) => a.numeroMesa.compareTo(b.numeroMesa));
    return comandas;
  }

  @override
  Future<void> atualizar(Comanda comanda) async {
    final db = await _helper.db;

    await db.transaction((txn) async {
      await txn.insert(
        'comandas',
        {
          'numeroMesa': comanda.numeroMesa,
          'estaAberta': comanda.estaAberta ? 1 : 0,
          'garcomId': comanda.garcom?.id,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      await txn.delete('itens_pedido', where: 'numeroMesa = ?', whereArgs: [comanda.numeroMesa]);

      for (var item in comanda.itens) {
        await txn.insert('itens_pedido', {
          'numeroMesa': comanda.numeroMesa,
          'produtoId': item.produto.id,
          'quantidade': item.quantidade,
        });
      }
    });
  }

  @override
  Future<void> resetar(int numeroMesa) async {
    final db = await _helper.db;
    await db.transaction((txn) async {
      await txn.delete('itens_pedido', where: 'numeroMesa = ?', whereArgs: [numeroMesa]);
      await txn.update(
        'comandas',
        {'estaAberta': 0, 'garcomId': null},
        where: 'numeroMesa = ?',
        whereArgs: [numeroMesa],
      );
    });
  }

  @override
  Future<void> redimensionar(int novaQtd) async {
    final db = await _helper.db;
    final List<Map<String, dynamic>> atual = await db.query('comandas');
    
    if (novaQtd > atual.length) {
      for (int i = atual.length + 1; i <= novaQtd; i++) {
        await db.insert('comandas', {
          'numeroMesa': i,
          'estaAberta': 0,
        });
      }
    } else if (novaQtd < atual.length) {
      await db.delete('comandas', where: 'numeroMesa > ?', whereArgs: [novaQtd]);
      await db.delete('itens_pedido', where: 'numeroMesa > ?', whereArgs: [novaQtd]);
    }
  }
}
