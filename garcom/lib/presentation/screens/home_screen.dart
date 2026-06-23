import 'package:flutter/material.dart';
import '../../data/websocket/websocket_service.dart';
import '../../domain/entities/entities.dart';
import '../viewmodels/garcom_viewmodel.dart';

const _orange      = Color(0xFFF97316);
const _orangeDark  = Color(0xFFEA580C);
const _orangeLight = Color(0xFFFFF7ED);
const _orangeMid   = Color(0xFFFFEDD5);
const _red         = Color(0xFFEF4444);
const _redLight    = Color(0xFFFEF2F2);
const _green       = Color(0xFF22C55E);
const _greenLight  = Color(0xFFF0FDF4);
const _muted       = Color(0xFF78716C);
const _border      = Color(0xFFE7E5E4);
const _bg          = Color(0xFFFAFAF9);

String fmtMoeda(double v) =>
    'R\$ ${v.toStringAsFixed(2).replaceAll('.', ',')}';

/// Tela principal — grid de mesas + painel de pedido.
class HomeScreen extends StatelessWidget {
  final GarcomViewModel viewModel;
  const HomeScreen({super.key, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: _bg,
          appBar: _buildAppBar(context),
          body: viewModel.isConectado
              ? _buildBody(context)
              : _buildReconectando(),
        );
      },
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final status = viewModel.connectionStatus;
    final Color cor;
    final String label;
    switch (status) {
      case WsConnectionStatus.conectado:
        cor = _green; label = 'Conectado';
      case WsConnectionStatus.conectando:
        cor = _orange; label = 'Conectando...';
      default:
        cor = _red; label = 'Desconectado';
    }

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: _orange,
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: const Text('EU',
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13)),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('EatUP Garçom',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87)),
          Row(
            children: [
              Container(
                  width: 7,
                  height: 7,
                  decoration:
                      BoxDecoration(shape: BoxShape.circle, color: cor)),
              const SizedBox(width: 4),
              Text(label,
                  style: TextStyle(fontSize: 11, color: cor)),
            ],
          ),
        ],
      ),
      actions: [
        if (viewModel.mesaAtiva != null)
          TextButton.icon(
            onPressed: () => viewModel.selecionarMesa(viewModel.mesaAtiva!),
            icon: const Icon(Icons.close, size: 16),
            label: const Text('Fechar'),
            style: TextButton.styleFrom(foregroundColor: _muted),
          ),
        const SizedBox(width: 8),
      ],
    );
  }

  // ── Corpo principal ────────────────────────────────────────────────────────
  Widget _buildBody(BuildContext context) {
    if (viewModel.mesaAtiva != null) {
      return _PainelPedido(vm: viewModel);
    }
    return _GridMesas(vm: viewModel);
  }

  Widget _buildReconectando() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: _orange),
          const SizedBox(height: 16),
          const Text('Reconectando ao servidor...',
              style: TextStyle(color: _muted)),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: viewModel.conectar,
            child: const Text('Tentar agora'),
          ),
        ],
      ),
    );
  }
}

// ── Grid de mesas ─────────────────────────────────────────────────────────────

class _GridMesas extends StatelessWidget {
  final GarcomViewModel vm;
  const _GridMesas({required this.vm});

  @override
  Widget build(BuildContext context) {
    if (vm.mesas.isEmpty) {
      return const Center(
        child: Text('Aguardando dados do servidor...',
            style: TextStyle(color: _muted)));
    }

    return Column(
      children: [
        // Estatísticas
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          color: Colors.white,
          child: Row(
            children: [
              _StatPill(
                  '${vm.mesas.where((m) => m.aberta).length} ocupadas',
                  _red,
                  _redLight),
              const SizedBox(width: 8),
              _StatPill(
                  '${vm.mesas.where((m) => !m.aberta).length} livres',
                  _green,
                  _greenLight),
            ],
          ),
        ),
        const Divider(height: 1, color: _border),

        // Grid
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(14),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: vm.mesas.length,
            itemBuilder: (ctx, i) => _MesaCard(
              mesa: vm.mesas[i],
              onTap: () => vm.selecionarMesa(vm.mesas[i].numero),
            ),
          ),
        ),
        // Legenda
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Row(children: [
            _dot(_green), const SizedBox(width: 4),
            const Text('Livre', style: TextStyle(fontSize: 11, color: _muted)),
            const SizedBox(width: 16),
            _dot(_red), const SizedBox(width: 4),
            const Text('Ocupada', style: TextStyle(fontSize: 11, color: _muted)),
          ]),
        ),
      ],
    );
  }

  Widget _dot(Color c) => Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(shape: BoxShape.circle, color: c));
}

class _MesaCard extends StatelessWidget {
  final MesaEstado mesa;
  final VoidCallback onTap;
  const _MesaCard({required this.mesa, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cor    = mesa.aberta ? _redLight : _greenLight;
    final borda  = mesa.aberta ? _red : _green;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: cor,
          border: Border.all(color: borda, width: 1.5),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Stack(
          children: [
            Positioned(
              top: 7, right: 7,
              child: Container(
                width: 8, height: 8,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: mesa.aberta ? _red : _green),
              ),
            ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('M${mesa.numero}',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Colors.black87)),
                  if (mesa.aberta) ...[
                    Text(fmtMoeda(mesa.total),
                        style: const TextStyle(
                            fontSize: 11, color: _red, fontWeight: FontWeight.w500)),
                    if (mesa.garcom != null)
                      Text(mesa.garcom!.split(' ').first,
                          style: const TextStyle(fontSize: 10, color: _muted)),
                  ] else
                    const Text('Livre',
                        style: TextStyle(fontSize: 11, color: _green)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Painel de pedido ──────────────────────────────────────────────────────────

class _PainelPedido extends StatefulWidget {
  final GarcomViewModel vm;
  const _PainelPedido({required this.vm});

  @override
  State<_PainelPedido> createState() => _PainelPedidoState();
}

class _PainelPedidoState extends State<_PainelPedido>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    final cats = widget.vm.categorias;
    _tabCtrl = TabController(length: cats.isEmpty ? 1 : cats.length, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm   = widget.vm;
    final mesa = vm.mesaAtual;
    if (mesa == null) return const SizedBox();
    final cats = vm.categorias;

    return Column(
      children: [
        // Header da mesa
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          color: Colors.white,
          child: Row(
            children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Mesa ${mesa.numero}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 18)),
                Text(
                  mesa.aberta ? '${mesa.itens.length} itens' : 'Livre',
                  style: const TextStyle(fontSize: 12, color: _muted),
                ),
              ]),
              const Spacer(),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                const Text('Total',
                    style: TextStyle(fontSize: 11, color: _muted)),
                Text(fmtMoeda(mesa.total),
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: _orangeDark)),
              ]),
            ],
          ),
        ),

        // Itens da comanda atual
        if (mesa.itens.isNotEmpty)
          Container(
            color: Colors.white,
            constraints: const BoxConstraints(maxHeight: 180),
            child: ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: mesa.itens.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, color: _border),
              itemBuilder: (ctx, i) {
                final it = mesa.itens[i];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: _orangeMid,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        alignment: Alignment.center,
                        child: Text('${it.quantidade}',
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: _orangeDark)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(it.nome,
                            style: const TextStyle(fontSize: 14)),
                      ),
                      Text(fmtMoeda(it.total),
                          style: const TextStyle(
                              fontSize: 13,
                              color: _muted,
                              fontFamily: 'monospace')),
                    ],
                  ),
                );
              },
            ),
          ),

        const Divider(height: 1, color: _border),

        // Tabs de categoria
        if (cats.isNotEmpty)
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabCtrl,
              isScrollable: true,
              labelColor: _orangeDark,
              unselectedLabelColor: _muted,
              indicatorColor: _orange,
              tabAlignment: TabAlignment.start,
              tabs: cats.map((c) => Tab(text: c)).toList(),
            ),
          ),

        // Lista de produtos por categoria
        Expanded(
          child: cats.isEmpty
              ? const Center(
                  child: Text('Sem produtos disponíveis',
                      style: TextStyle(color: _muted)))
              : TabBarView(
                  controller: _tabCtrl,
                  children: cats.map((cat) {
                    final prods = vm.produtosDaCategoria(cat);
                    return ListView.separated(
                      padding: const EdgeInsets.all(14),
                      itemCount: prods.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: 8),
                      itemBuilder: (ctx, i) =>
                          _ProdutoCard(
                        produto: prods[i],
                        onAdicionar: () => vm.adicionarItem(prods[i].id),
                      ),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }
}

class _ProdutoCard extends StatelessWidget {
  final Produto produto;
  final VoidCallback onAdicionar;
  const _ProdutoCard({required this.produto, required this.onAdicionar});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(produto.nome,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14)),
                const SizedBox(height: 2),
                Text(fmtMoeda(produto.preco),
                    style: const TextStyle(
                        fontSize: 14,
                        color: _orangeDark,
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          GestureDetector(
            onTap: onAdicionar,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: _orange,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 22),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Widgets auxiliares ────────────────────────────────────────────────────────

class _StatPill extends StatelessWidget {
  final String label;
  final Color cor, bg;
  const _StatPill(this.label, this.cor, this.bg);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cor.withOpacity(0.3)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(shape: BoxShape.circle, color: cor)),
        const SizedBox(width: 5),
        Text(label, style: TextStyle(fontSize: 12, color: cor)),
      ]),
    );
  }
}
