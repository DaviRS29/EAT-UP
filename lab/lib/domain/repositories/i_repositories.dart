import '../entities/produto.dart';
import '../entities/comanda.dart';
import '../entities/garcom.dart';

abstract class IProdutoRepository {
  Future<List<Produto>> listarTodos();
  Future<void> adicionar(Produto produto);
  Future<void> atualizar(Produto produto);
  Future<void> remover(String id);
}

abstract class IComandaRepository {
  Future<List<Comanda>> listarTodas();
  Future<void> atualizar(Comanda comanda);
  Future<void> resetar(int numeroMesa);
  Future<void> redimensionar(int novaQtd);
}

abstract class IGarcomRepository {
  Future<List<Garcom>> listarTodos();
  Future<void> adicionar(Garcom garcom);
  Future<void> remover(String id);
}
