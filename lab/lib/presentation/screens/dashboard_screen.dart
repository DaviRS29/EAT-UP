import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/websocket_desktop_service.dart';
import '../../data/datasources/sqlite_helper.dart';
import '../../data/repositories/sqlite_produto_repository.dart';
import '../../data/repositories/sqlite_garcom_repository.dart';
import '../../data/repositories/sqlite_comanda_repository.dart';
import '../../domain/entities/produto.dart';
import '../../domain/entities/garcom.dart';
import '../viewmodels/cardapio_viewmodel.dart';
import '../viewmodels/dashboard_viewmodel.dart';
import '../viewmodels/garcom_viewmodel.dart';
import '../viewmodels/produto_viewmodel.dart';
import '../views/view_garcons.dart';
import '../views/view_mesas.dart';
import '../views/view_produtos.dart';
import '../views/view_qrcode.dart';
import '../views/view_relatorios.dart';
import '../widgets/painel_mesa.dart';
import '../widgets/sidebar.dart';
import '../widgets/topbar.dart';
import '../modals/modal_configurar_mesas.dart';
import '../modals/modal_produto.dart';
import '../modals/modal_garcom.dart';
import '../modals/modal_recibo.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _dbHelper = SqliteHelper();

  late final _produtoRepo = SqliteProdutoRepository(_dbHelper);
  late final _garcomRepo = SqliteGarcomRepository(_dbHelper);
  late final _comandaRepo = SqliteComandaRepository(_dbHelper);

  late final DashboardViewModel _dashVM;
  late final ProdutoViewModel _prodVM;
  late final GarcomViewModel _garcVM;
  late final CardapioViewModel _cardVM;

  final wsDesktop = WebSocketDesktopService(host: 'localhost', port: 8765);

  @override
  void initState() {
    super.initState();

    _dashVM = DashboardViewModel(
      produtoRepo: _produtoRepo,
      garcomRepo: _garcomRepo,
      comandaRepo: _comandaRepo,
      ws: wsDesktop,
    );

    _prodVM = ProdutoViewModel(_produtoRepo);
    _garcVM = GarcomViewModel(_garcomRepo);
    _cardVM = CardapioViewModel();

    _initWebSocket();
  }

  Future<void> _initWebSocket() async {
    await wsDesktop.conectar();
    _sincronizarCatalogo();
    wsDesktop.enviarQuantidadeMesas(_dashVM.quantidadeMesas);
  }

  void _sincronizarCatalogo() async {
    final produtos = await _produtoRepo.listarTodos();
    wsDesktop.enviarCatalogo(
      produtos.map((p) => p.toMap()).toList(),
    );
  }

  @override
  void dispose() {
    _dashVM.dispose();
    _prodVM.dispose();
    _garcVM.dispose();
    _cardVM.dispose();
    wsDesktop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // O ListenableBuilder aqui já observa todos os ViewModels.
    // Qualquer mudança em _garcVM.garcons disparará um rebuild automático.
    return ListenableBuilder(
      listenable:
          Listenable.merge([_dashVM, _prodVM, _garcVM, _cardVM, wsDesktop]),
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.bg,
          body: Row(
            children: [
              AppSidebar(
                navIndex: _dashVM.navIndex,
                onNavTap: _dashVM.setNavIndex,
                onConfigurar: () => ModalConfigurarMesas.show(
                  context,
                  quantidadeAtual: _dashVM.quantidadeMesas,
                  onConfirmar: _dashVM.redimensionarMesas,
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    AppTopBar(
                      navIndex: _dashVM.navIndex,
                      mesasOcupadas: _dashVM.mesasOcupadas,
                      mesasLivres: _dashVM.mesasLivres,
                      totalEmAberto: _dashVM.totalEmAberto,
                      quantidadeMesas: _dashVM.quantidadeMesas,
                      onConfigurarMesas: () => ModalConfigurarMesas.show(
                        context,
                        quantidadeAtual: _dashVM.quantidadeMesas,
                        onConfirmar: _dashVM.redimensionarMesas,
                      ),
                    ),
                    Expanded(child: _buildView()),
                  ],
                ),
              ),
              if (_dashVM.navIndex == 0)
                PainelMesa(
                  comanda: _dashVM.comandaAtual,
                  garcons: _garcVM.garcons, // Usa os garçons do garcomViewModel
                  produtos: _prodVM.produtos, // Usa os produtos do produtoViewModel
                  onAdicionarItem: _dashVM.adicionarItem,
                  onAlterarQuantidade: _dashVM.alterarQuantidade,
                  onAtribuirGarcom: _dashVM.atribuirGarcom,
                  onFecharConta: () => _abrirRecibo(context),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildView() {
    switch (_dashVM.navIndex) {
      case 0:
        return ViewMesas(
          comandas: _dashVM.comandas,
          mesaSelecionada: _dashVM.mesaSelecionada,
          onSelecionarMesa: _dashVM.selecionarMesa,
        );
      case 1:
        return ViewProdutos(
          produtos: _prodVM.produtos,
          mesaSelecionada: _dashVM.mesaSelecionada,
          onNovoProduto: () => _showModalProduto(context),
          onEditarProduto: (p) => _showModalProduto(context, editar: p),
          onRemoverProduto: (id) async {
            await _prodVM.remover(id);
            _sincronizarCatalogo();
          },
          onAdicionarAMesa: (p) {
            _dashVM.adicionarItem(p);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                    '${p.nome} adicionado à Mesa ${_dashVM.mesaSelecionada! + 1}'),
                backgroundColor: AppColors.green,
                duration: const Duration(seconds: 1),
              ),
            );
          },
        );
      case 2:
        // Removido o FutureBuilder: simplificação seguindo o padrão Listenable
        return ViewGarcons(
          garcons: _garcVM.garcons,
          comandas: _dashVM.comandas,
          onNovoGarcom: () => _showModalGarcom(context),
          onRemoverGarcom: (id) => _garcVM.remover(id),
        );
      case 3:
        return ViewRelatorios(
          historico: _dashVM.historico,
          totalFaturado: _dashVM.totalFaturado,
          itensTotais: _dashVM.itensTotais,
        );
      case 4:
        return ViewQRCode(
          produtos: _prodVM.produtos,
          cardapioVM: _cardVM,
        );
      default:
        return const Center(child: Text('Carregando...'));
    }
  }

  void _showModalProduto(BuildContext ctx, {Produto? editar}) {
    ModalProduto.show(
      ctx,
      editar: editar,
      onSalvar: (nome, preco, cat) async {
        if (editar == null) {
          await _prodVM.adicionar(nome, preco, cat);
        } else {
          await _prodVM.atualizar(
              editar.copyWith(nome: nome, preco: preco, categoria: cat));
        }
        _sincronizarCatalogo();
      },
    );
  }

  void _showModalGarcom(BuildContext ctx) {
    ModalGarcom.show(
      ctx,
      onSalvar: (nome, codigo) => _garcVM.adicionar(nome, codigo),
    );
  }

  void _abrirRecibo(BuildContext ctx) {
    if (_dashVM.comandaAtual == null) return;
    final numeroMesa = _dashVM.comandaAtual!.numeroMesa;
    ModalRecibo.show(
      ctx,
      comanda: _dashVM.comandaAtual!,
      onConfirmar: () {
        _dashVM.confirmarPagamento();
        wsDesktop.enviarMesaLiberada(numeroMesa);
      },
    );
  }
}
