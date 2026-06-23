import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/constants/ws_protocol.dart';
import '../../data/websocket/websocket_service.dart';
import '../../domain/entities/entities.dart';

/// ViewModel do app do garçom.
///
/// REGRA: o garçom NUNCA muda o estado local diretamente.
///   - Toca em "+ Batata Frita" → envia pedido_novo ao servidor
///   - Servidor processa e faz broadcast → _procesarMesaAtualizada()
///   - Somente aí a UI atualiza
///
/// Isso garante que o estado do garçom e do caixa sejam sempre iguais.
class GarcomViewModel extends ChangeNotifier {
  final WebSocketService _ws;

  GarcomViewModel(this._ws) {
    _ws.mensagens.listen(_onMensagem);
    _ws.status.listen((s) {
      connectionStatus = s;
      notifyListeners();
    });
  }

  // ── Estado (sempre vem do servidor) ──────────────────────────────────────
  WsConnectionStatus connectionStatus = WsConnectionStatus.desconectado;
  List<MesaEstado>   mesas    = [];
  List<Produto>      catalogo = [];
  int?               mesaAtiva;
  String?            erro;

  // ── Getters ───────────────────────────────────────────────────────────────
  MesaEstado? get mesaAtual =>
      mesaAtiva != null
          ? mesas.firstWhere(
              (m) => m.numero == mesaAtiva,
              orElse: () => MesaEstado(
                numero: mesaAtiva!, aberta: false, itens: [], total: 0),
            )
          : null;

  List<String> get categorias =>
      catalogo.map((p) => p.categoria).toSet().toList()..sort();

  List<Produto> produtosDaCategoria(String cat) =>
      catalogo.where((p) => p.categoria == cat).toList();

  bool get isConectado => connectionStatus == WsConnectionStatus.conectado;

  // ── Processamento de mensagens do servidor ────────────────────────────────

  void _onMensagem(Map<String, dynamic> dados) {
    switch (dados['tipo'] as String?) {
      case WsProtocol.estadoCompleto:
        _processarEstadoCompleto(dados);
      case WsProtocol.mesaAtualizada:
        _processarMesaAtualizada(dados);
      case WsProtocol.catalogoAtualizado:
        _processarCatalogo(dados['catalogo'] as List<dynamic>? ?? []);
      case WsProtocol.erro:
        erro = dados['detalhe'] as String?;
        notifyListeners();
    }
  }

  void _processarEstadoCompleto(Map<String, dynamic> dados) {
    final rawMesas = dados['mesas'] as Map<String, dynamic>? ?? {};
    mesas = rawMesas.entries
        .map((e) => MesaEstado.fromMap(
              int.parse(e.key),
              e.value as Map<String, dynamic>,
            ))
        .toList()
      ..sort((a, b) => a.numero.compareTo(b.numero));

    _processarCatalogo(dados['catalogo'] as List<dynamic>? ?? []);

    // Se a mesa selecionada não existe mais, deseleciona
    if (mesaAtiva != null && mesas.every((m) => m.numero != mesaAtiva)) {
      mesaAtiva = null;
    }
    notifyListeners();
  }

  void _processarMesaAtualizada(Map<String, dynamic> dados) {
    final numero = dados['mesa'] as int;
    final raw    = dados['dados'] as Map<String, dynamic>;
    final nova   = MesaEstado.fromMap(numero, raw);
    final idx    = mesas.indexWhere((m) => m.numero == numero);

    if (idx >= 0) {
      mesas[idx] = nova;
    } else {
      mesas.add(nova);
      mesas.sort((a, b) => a.numero.compareTo(b.numero));
    }
    notifyListeners();
  }

  void _processarCatalogo(List<dynamic> rawCat) {
    catalogo = rawCat
        .map((e) => Produto.fromMap(e as Map<String, dynamic>))
        .toList();
    notifyListeners();
  }

  // ── Ações ─────────────────────────────────────────────────────────────────

  void conectar() => _ws.conectar();

  void selecionarMesa(int numero) {
    mesaAtiva = mesaAtiva == numero ? null : numero;
    notifyListeners();
  }

  /// CORRETO: envia evento ao servidor e aguarda broadcast de volta.
  /// NÃO atualiza mesas[] aqui — o servidor confirma via mesa_atualizada.
  void adicionarItem(String produtoId) {
    if (mesaAtiva == null) return;
    _ws.enviarPedido(mesa: mesaAtiva!, produtoId: produtoId);
  }

  void limparErro() {
    erro = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _ws.dispose();
    super.dispose();
  }
}
