import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as ws_status;

/// Serviço WebSocket do lado do desktop (caixa).
///
/// REGRA: o desktop nunca altera estado local diretamente.
/// Toda ação que afeta mesas (adicionar item, alterar qtd, liberar)
/// é enviada ao servidor, que processa e faz broadcast para todos.
class WebSocketDesktopService extends ChangeNotifier {
  final String host;
  final int port;

  WebSocketDesktopService({this.host = 'localhost', this.port = 8765});

  WebSocketChannel? _channel;
  bool _conectado = false;
  bool _disposed  = false;
  Timer? _reconnectTimer;

  bool get conectado => _conectado;

  // Callbacks registrados pelo DashboardViewModel
  void Function(Map<String, dynamic> estado)? onEstadoRecebido;
  void Function(int mesa, Map<String, dynamic> dados)? onMesaAtualizada;
  void Function(List<dynamic> catalogo)? onCatalogoAtualizado;

  // ── Conexão ───────────────────────────────────────────────────────────────
  Future<void> conectar() async {
    if (_conectado) return;
    try {
      final uri = Uri.parse('ws://$host:$port');
      _channel = WebSocketChannel.connect(uri);
      await _channel!.ready;
      _conectado = true;
      notifyListeners();

      _enviar({'tipo': 'identificar', 'tipo_cliente': 'caixa', 'nome': 'Caixa'});

      _channel!.stream.listen(
        _onMensagem,
        onDone:  _onDesconectado,
        onError: (_) => _onDesconectado(),
      );
    } catch (_) {
      _onDesconectado();
    }
  }

  void _onDesconectado() {
    if (_disposed) return;
    _conectado = false;
    notifyListeners();
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 3), conectar);
  }

  void _onMensagem(dynamic raw) {
    try {
      final dados = json.decode(raw as String) as Map<String, dynamic>;
      switch (dados['tipo'] as String?) {
        case 'estado_completo':
          onEstadoRecebido?.call(dados);
        case 'mesa_atualizada':
          onMesaAtualizada?.call(
            dados['mesa'] as int,
            dados['dados'] as Map<String, dynamic>,
          );
        case 'catalogo_atualizado':
          onCatalogoAtualizado?.call(dados['catalogo'] as List<dynamic>);
      }
    } catch (_) {}
  }

  // ── Envios ────────────────────────────────────────────────────────────────

  /// Desktop adicionou um produto a uma mesa.
  /// Servidor processa e faz broadcast — garçons verão o item aparecer.
  void enviarItemAdicionado({
    required int mesa,
    required String produtoId,
    String garcom = '',
  }) {
    _enviar({
      'tipo':       'item_adicionado',
      'mesa':       mesa,
      'produto_id': produtoId,
      'garcom':     garcom,
    });
  }

  /// Desktop alterou a quantidade de um item (+1 ou -1).
  /// Servidor processa e faz broadcast para todos.
  void enviarItemAlterado({
    required int mesa,
    required String produtoId,
    required int delta,
  }) {
    _enviar({
      'tipo':       'item_alterado',
      'mesa':       mesa,
      'produto_id': produtoId,
      'delta':      delta,
    });
  }

  /// Caixa liberou mesa após pagamento.
  void enviarMesaLiberada(int numeroMesa) {
    _enviar({'tipo': 'mesa_liberar', 'mesa': numeroMesa});
  }

  /// Desktop alterou quantidade de mesas.
  void enviarQuantidadeMesas(int quantidade) {
    _enviar({'tipo': 'quantidade_mesas', 'quantidade': quantidade});
  }

  /// Desktop atualizou catálogo — sincroniza com garçons.
  void enviarCatalogo(List<Map<String, dynamic>> catalogo) {
    _enviar({'tipo': 'catalogo_atualizar', 'catalogo': catalogo});
  }

  void _enviar(Map<String, dynamic> dados) {
    if (!_conectado) return;
    try { _channel?.sink.add(json.encode(dados)); } catch (_) {}
  }

  @override
  void dispose() {
    _disposed = true;
    _reconnectTimer?.cancel();
    _channel?.sink.close(ws_status.normalClosure);
    super.dispose();
  }
}