import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as ws_status;

enum WsConnectionStatus { desconectado, conectando, conectado, erro }

/// Gerencia a conexão WebSocket com reconexão automática.
/// Expõe um Stream de mensagens decodificadas (Map<String, dynamic>).
class WebSocketService {
  final String host;
  final int port;
  final String nomeGarcom;

  WebSocketService({
    required this.host,
    required this.port,
    required this.nomeGarcom,
  });

  WebSocketChannel? _channel;
  Timer? _reconnectTimer;
  bool _disposed = false;

  // ── Streams públicos ──────────────────────────────────────────────────────
  final _mensagensController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _statusController =
      StreamController<WsConnectionStatus>.broadcast();

  Stream<Map<String, dynamic>> get mensagens => _mensagensController.stream;
  Stream<WsConnectionStatus>   get status    => _statusController.stream;

  WsConnectionStatus _statusAtual = WsConnectionStatus.desconectado;
  WsConnectionStatus get statusAtual => _statusAtual;

  // ── Conexão ───────────────────────────────────────────────────────────────
  Future<void> conectar() async {
    if (_statusAtual == WsConnectionStatus.conectando ||
        _statusAtual == WsConnectionStatus.conectado) return;

    _setStatus(WsConnectionStatus.conectando);
    try {
      final uri = Uri.parse('ws://$host:$port');
      _channel = WebSocketChannel.connect(uri);
      await _channel!.ready;
      _setStatus(WsConnectionStatus.conectado);

      // Identifica como garçom
      _enviarRaw({
        'tipo': 'identificar',
        'tipo_cliente': 'garcom',
        'nome': nomeGarcom,
      });

      _channel!.stream.listen(
        (raw) {
          try {
            final dados = json.decode(raw as String) as Map<String, dynamic>;
            _mensagensController.add(dados);
          } catch (_) {}
        },
        onDone:  _onDisconnected,
        onError: (_) => _onDisconnected(),
      );
    } catch (e) {
      _setStatus(WsConnectionStatus.erro);
      _agendarReconexao();
    }
  }

  void _onDisconnected() {
    if (_disposed) return;
    _setStatus(WsConnectionStatus.desconectado);
    _agendarReconexao();
  }

  void _agendarReconexao() {
    if (_disposed) return;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 3), conectar);
  }

  // ── Envio de mensagens ────────────────────────────────────────────────────
  void _enviarRaw(Map<String, dynamic> dados) {
    if (_statusAtual != WsConnectionStatus.conectado) return;
    try {
      _channel?.sink.add(json.encode(dados));
    } catch (_) {}
  }

  /// Envia um pedido de item para uma mesa.
  void enviarPedido({
    required int mesa,
    required String produtoId,
  }) {
    _enviarRaw({
      'tipo':       'pedido_novo',
      'mesa':       mesa,
      'produto_id': produtoId,
      'garcom':     nomeGarcom,
    });
  }

  // ── Limpeza ───────────────────────────────────────────────────────────────
  void _setStatus(WsConnectionStatus s) {
    _statusAtual = s;
    _statusController.add(s);
  }

  void dispose() {
    _disposed = true;
    _reconnectTimer?.cancel();
    _channel?.sink.close(ws_status.normalClosure);
    _mensagensController.close();
    _statusController.close();
  }
}
