import '../../domain/entities/comanda.dart';
import '../../domain/entities/garcom.dart';
import '../../domain/entities/mesa.dart';
import '../../domain/entities/produto.dart';
import '../../domain/repositories/i_repositories.dart';
import '../../domain/repositories/mesa_repository.dart';

class InMemoryProdutoRepository implements IProdutoRepository {
  final List<Produto> _produtos = [
    const Produto(
      id: '1',
      nome: 'Cerveja 600ml',
      preco: 15.00,
      categoria: 'Bebidas',
      descricao: 'Cerveja gelada, refrescante.',
    ),
    const Produto(
      id: '2',
      nome: 'Batata Frita',
      preco: 35.00,
      categoria: 'Petiscos',
      descricao: 'Batata crocante.',
    ),
  ];

  @override
  Future<List<Produto>> listarTodos() async => List.unmodifiable(_produtos);

  @override
  Future<void> adicionar(Produto produto) async => _produtos.add(produto);

  @override
  Future<void> atualizar(Produto produto) async {
    final idx = _produtos.indexWhere((p) => p.id == produto.id);
    if (idx != -1) _produtos[idx] = produto;
  }

  @override
  Future<void> remover(String id) async => _produtos.removeWhere((p) => p.id == id);
}

class InMemoryGarcomRepository implements IGarcomRepository {
  final List<Garcom> _garcons = [
    const Garcom(id: 'g1', nome: 'Ana Paula', codigo: 'G001'),
    const Garcom(id: 'g2', nome: 'Carlos Souza', codigo: 'G002'),
  ];

  @override
  Future<List<Garcom>> listarTodos() async => List.unmodifiable(_garcons);

  @override
  Future<void> adicionar(Garcom garcom) async => _garcons.add(garcom);

  @override
  Future<void> remover(String id) async => _garcons.removeWhere((g) => g.id == id);
}

class InMemoryComandaRepository implements IComandaRepository {
  late List<Comanda> _comandas;

  InMemoryComandaRepository({int quantidadeMesas = 20}) {
    _comandas = List.generate(
      quantidadeMesas,
      (i) => Comanda(numeroMesa: i + 1),
    );
  }

  @override
  Future<List<Comanda>> listarTodas() async => _comandas;

  @override
  Future<void> atualizar(Comanda comanda) async {
    final idx = _comandas.indexWhere((c) => c.numeroMesa == comanda.numeroMesa);
    if (idx != -1) _comandas[idx] = comanda;
  }

  @override
  Future<void> resetar(int numeroMesa) async {
    final idx = _comandas.indexWhere((c) => c.numeroMesa == numeroMesa);
    if (idx != -1) _comandas[idx] = Comanda(numeroMesa: numeroMesa);
  }

  @override
  Future<void> redimensionar(int novaQtd) async {
    if (novaQtd > _comandas.length) {
      for (int i = _comandas.length + 1; i <= novaQtd; i++) {
        _comandas.add(Comanda(numeroMesa: i));
      }
    } else if (novaQtd < _comandas.length) {
      _comandas = _comandas.sublist(0, novaQtd);
    }
  }
}

class InMemoryMesaRepository implements MesaRepository {
  final List<Mesa> _mesas = [];

  @override
  Future<void> criarMesa(Mesa mesa) async {
    _mesas.add(mesa);
  }

  @override
  Future<Mesa?> obterMesa(int numero) async {
    try {
      return _mesas.firstWhere((m) => m.numero == numero);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<Mesa?> obterMesaPorToken(String token) async {
    try {
      return _mesas.firstWhere((m) => m.token == token);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<List<Mesa>> listarMesas() async {
    return List.unmodifiable(_mesas);
  }

  @override
  Future<void> atualizarMesa(Mesa mesa) async {
    final idx = _mesas.indexWhere((m) => m.numero == mesa.numero);
    if (idx != -1) {
      _mesas[idx] = mesa;
    }
  }

  @override
  Future<void> deletarMesa(int numero) async {
    _mesas.removeWhere((m) => m.numero == numero);
  }

  @override
  Stream<List<Mesa>> observarMesas() {
    return Stream.value(List.unmodifiable(_mesas));
  }
}
