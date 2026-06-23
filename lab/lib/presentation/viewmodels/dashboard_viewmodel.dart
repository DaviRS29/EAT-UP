import 'package:eatup/core/utils/websocket_desktop_service.dart';
import 'package:flutter/material.dart';
import '../../domain/entities/comanda.dart';
import '../../domain/entities/garcom.dart';
import '../../domain/entities/historico_venda.dart';
import '../../domain/entities/item_pedido.dart';
import '../../domain/entities/produto.dart';
import '../../domain/repositories/i_repositories.dart';
import '../../domain/use_cases/comanda_use_cases.dart';

class DashboardViewModel extends ChangeNotifier {
  final IProdutoRepository _produtoRepo;
  final IGarcomRepository _garcomRepo;
  final IComandaRepository _comandaRepo;
  final WebSocketDesktopService _ws;

  final _fecharContaUC = FecharContaUseCase();

  DashboardViewModel({
    required IProdutoRepository produtoRepo,
    required IGarcomRepository garcomRepo,
    required IComandaRepository comandaRepo,
    required WebSocketDesktopService ws,
  })  : _produtoRepo = produtoRepo,
        _garcomRepo = garcomRepo,
        _comandaRepo = comandaRepo,
        _ws = ws {
    _registrarCallbacksWS();
    _ws.conectar();
    carregarDadosIniciais();
  }

  // ── Estado ────────────────────────────────────────────────────────────────
  int navIndex = 0;
  int? mesaSelecionada;
  int quantidadeMesas = 0;
  List<Comanda> comandas = [];

  List<Produto> _produtos = [];
  List<Garcom> _garcons = [];
  
  final List<HistoricoVenda> historico = [];
  double totalFaturado = 0;
  int itensTotais = 0;

  // ── Getters ───────────────────────────────────────────────────────────────
  List<Produto> get produtos => _produtos;
  List<Garcom> get garcons => _garcons;
  bool get wsConectado => _ws.conectado;

  Comanda? get comandaAtual =>
      mesaSelecionada != null && mesaSelecionada! < comandas.length
          ? comandas[mesaSelecionada!]
          : null;

  int get mesasOcupadas => comandas.where((c) => c.estaAberta).length;
  int get mesasLivres => quantidadeMesas - mesasOcupadas;
  double get totalEmAberto => comandas.fold(0.0, (s, c) => s + c.totalComanda);
  double get ticketMedio =>
      historico.isNotEmpty ? totalFaturado / historico.length : 0.0;

  // ── Inicialização ─────────────────────────────────────────────────────────

  Future<void> carregarDadosIniciais() async {
    _produtos = await _produtoRepo.listarTodos();
    _garcons = await _garcomRepo.listarTodos();
    
    final mesasLocal = await _comandaRepo.listarTodas();
    
    // Se o banco for novo e não tiver mesas, cria as 20 padrão
    if (mesasLocal.isEmpty) {
      await _comandaRepo.redimensionar(20);
      comandas = await _comandaRepo.listarTodas();
    } else {
      comandas = mesasLocal;
    }
    
    quantidadeMesas = comandas.length;
    notifyListeners();
  }

  // ── Callbacks do WebSocket ────────────────────────────────────────────────

  void _registrarCallbacksWS() {
    _ws.onEstadoRecebido = _aplicarEstadoCompleto;
    _ws.onMesaAtualizada = _aplicarMesaAtualizada;
    _ws.onCatalogoAtualizado = _aplicarCatalogo;
    _ws.addListener(() => notifyListeners());
  }

  void _aplicarEstadoCompleto(Map<String, dynamic> estado) async {
    final rawMesas = estado['mesas'] as Map<String, dynamic>? ?? {};
    final rawCat = estado['catalogo'] as List<dynamic>? ?? [];
    final novaQtd = estado['quantidade_mesas'] as int? ?? rawMesas.length;

    await _comandaRepo.redimensionar(novaQtd);
    for (var entry in rawMesas.entries) {
      final num = int.parse(entry.key);
      final dados = entry.value as Map<String, dynamic>;
      final comanda = _comandaDeMap(num, dados);
      await _comandaRepo.atualizar(comanda);
    }

    if (rawCat.isNotEmpty) _aplicarCatalogo(rawCat);
    await carregarDadosIniciais();
  }

  void _aplicarMesaAtualizada(int numero, Map<String, dynamic> dados) async {
    final comanda = _comandaDeMap(numero, dados);
    await _comandaRepo.atualizar(comanda);
    await carregarDadosIniciais();
  }

  void _aplicarCatalogo(List<dynamic> rawCat) async {
    for (final rawP in rawCat) {
      final p = Produto.fromMap(rawP as Map<String, dynamic>);
      final localProds = await _produtoRepo.listarTodos();
      if (localProds.every((x) => x.id != p.id)) {
        await _produtoRepo.adicionar(p);
      } else {
        await _produtoRepo.atualizar(p);
      }
    }
    await carregarDadosIniciais();
  }

  Comanda _comandaDeMap(int numero, Map<String, dynamic> dados) {
    final c = Comanda(numeroMesa: numero);
    c.estaAberta = dados['aberta'] as bool? ?? false;

    final nomeGarcom = dados['garcom'] as String?;
    if (nomeGarcom != null) {
      c.garcom = _garcons.cast<Garcom?>().firstWhere(
            (g) => g?.nome == nomeGarcom,
            orElse: () => null,
          );
    }

    for (final rawIt in (dados['itens'] as List<dynamic>? ?? [])) {
      final it = rawIt as Map<String, dynamic>;
      final prod = _produtos.cast<Produto?>().firstWhere(
            (p) => p?.id == it['produto_id'],
            orElse: () => null,
          );
      if (prod != null) {
        final item = ItemPedido(produto: prod);
        item.quantidade = it['quantidade'] as int? ?? 1;
        c.itens.add(item);
      }
    }
    return c;
  }

  // ── Navegação ─────────────────────────────────────────────────────────────

  void setNavIndex(int i) {
    navIndex = i;
    notifyListeners();
  }

  void selecionarMesa(int index) {
    mesaSelecionada = mesaSelecionada == index ? null : index;
    notifyListeners();
  }

  // ── Mesas ─────────────────────────────────────────────────────────────────

  void redimensionarMesas(int novaQtd) async {
    await _comandaRepo.redimensionar(novaQtd);
    _ws.enviarQuantidadeMesas(novaQtd);
    await carregarDadosIniciais();
  }

  // ── Itens da comanda ──────────────────────────────────────────────────────

  void adicionarItem(Produto p) {
    if (mesaSelecionada == null) return;
    final mesa = comandas[mesaSelecionada!];
    _ws.enviarItemAdicionado(
      mesa: mesa.numeroMesa,
      produtoId: p.id,
      garcom: mesa.garcom?.nome ?? '',
    );
  }

  void alterarQuantidade(int itemIdx, int delta) {
    if (mesaSelecionada == null) return;
    final mesa = comandas[mesaSelecionada!];
    final item = mesa.itens[itemIdx];
    _ws.enviarItemAlterado(
      mesa: mesa.numeroMesa,
      produtoId: item.produto.id,
      delta: delta,
    );
  }

  void atribuirGarcom(Garcom? g) async {
    if (mesaSelecionada == null) return;
    final comanda = comandas[mesaSelecionada!];
    comanda.garcom = g;
    await _comandaRepo.atualizar(comanda);
    notifyListeners();
  }

  // ── Fechamento ────────────────────────────────────────────────────────────

  void confirmarPagamento() async {
    if (mesaSelecionada == null) return;
    final c = comandas[mesaSelecionada!];

    historico.insert(0, _fecharContaUC.execute(c));
    totalFaturado += c.totalComanda;
    itensTotais += c.itens.fold(0, (s, i) => s + i.quantidade);

    await _comandaRepo.resetar(c.numeroMesa);
    _ws.enviarMesaLiberada(c.numeroMesa);
    mesaSelecionada = null;
    await carregarDadosIniciais();
  }

  // ── Produtos ──────────────────────────────────────────────────────────────

  Future<void> adicionarProduto(String nome, double preco, String categoria) async {
    await _produtoRepo.adicionar(Produto(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      nome: nome,
      preco: preco,
      categoria: categoria,
    ));
    await carregarDadosIniciais();
    _sincronizarCatalogo();
  }

  Future<void> atualizarProduto(Produto p) async {
    await _produtoRepo.atualizar(p);
    await carregarDadosIniciais();
    _sincronizarCatalogo();
  }

  Future<void> removerProduto(String id) async {
    await _produtoRepo.remover(id);
    await carregarDadosIniciais();
    _sincronizarCatalogo();
  }

  void _sincronizarCatalogo() {
    _ws.enviarCatalogo(
      _produtos.map((p) => p.toMap()).toList(),
    );
  }

  // ── Garçons ───────────────────────────────────────────────────────────────

  Future<void> adicionarGarcom(String nome, String codigo) async {
    await _garcomRepo.adicionar(Garcom(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      nome: nome,
      codigo: codigo.isEmpty
          ? 'G${(_garcons.length + 1).toString().padLeft(3, '0')}'
          : codigo,
    ));
    await carregarGarcons();
  }

  Future<void> carregarGarcons() async {
    _garcons = await _garcomRepo.listarTodos();
    notifyListeners();
  }

  Future<void> removerGarcom(String id) async {
    await _garcomRepo.remover(id);
    await carregarGarcons();
  }

  @override
  void dispose() {
    _ws.dispose();
    super.dispose();
  }
}
