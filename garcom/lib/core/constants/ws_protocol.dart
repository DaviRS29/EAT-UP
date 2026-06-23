/// Protocolo de mensagens WebSocket do EatUP.
///
/// Todas as mensagens são JSON com o campo "tipo" obrigatório.
/// Este arquivo é a fonte única de verdade para os tipos de mensagem
/// usados tanto no app do garçom quanto no desktop.
abstract class WsProtocol {
  // ── Tipos enviados pelo CLIENTE (garçom ou caixa) ─────────────────────
  static const String identificar       = 'identificar';
  static const String pedidoNovo        = 'pedido_novo';
  static const String mesaLiberar       = 'mesa_liberar';
  static const String catalogoAtualizar = 'catalogo_atualizar';
  static const String quantidadeMesas   = 'quantidade_mesas';

  // ── Tipos recebidos do SERVIDOR ───────────────────────────────────────
  static const String estadoCompleto    = 'estado_completo';
  static const String mesaAtualizada    = 'mesa_atualizada';
  static const String catalogoAtualizado = 'catalogo_atualizado';
  static const String erro              = 'erro';
}

/// Tipos de cliente para identificação no servidor.
abstract class TipoCliente {
  static const String caixa  = 'caixa';
  static const String garcom = 'garcom';
}

/// Builders de mensagem prontos para uso.
///
/// Exemplo:
///   ws.send(WsMensagem.identificar(tipo: TipoCliente.garcom, nome: 'Ana'));
abstract class WsMensagem {
  static Map<String, dynamic> identificar({
    required String tipo,
    required String nome,
  }) =>
      {'tipo': WsProtocol.identificar, 'tipo_cliente': tipo, 'nome': nome};

  static Map<String, dynamic> pedidoNovo({
    required int mesa,
    required String produtoId,
    required String garcom,
  }) =>
      {
        'tipo':       WsProtocol.pedidoNovo,
        'mesa':       mesa,
        'produto_id': produtoId,
        'garcom':     garcom,
      };

  static Map<String, dynamic> mesaLiberar(int mesa) =>
      {'tipo': WsProtocol.mesaLiberar, 'mesa': mesa};

  static Map<String, dynamic> quantidadeMesas(int quantidade) =>
      {'tipo': WsProtocol.quantidadeMesas, 'quantidade': quantidade};

  static Map<String, dynamic> catalogoAtualizar(List<Map<String, dynamic>> catalogo) =>
      {'tipo': WsProtocol.catalogoAtualizar, 'catalogo': catalogo};
}
