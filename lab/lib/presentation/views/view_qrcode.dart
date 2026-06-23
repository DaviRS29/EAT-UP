import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../domain/entities/produto.dart';
import '../viewmodels/cardapio_viewmodel.dart';

/// Aba QR Code — URL editável, QR Code gerado via API gratuita,
/// preview do cardápio e exportação JSON/TXT.
class ViewQRCode extends StatefulWidget {
  final List<Produto> produtos;
  final CardapioViewModel cardapioVM;

  const ViewQRCode({
    super.key,
    required this.produtos,
    required this.cardapioVM,
  });

  @override
  State<ViewQRCode> createState() => _ViewQRCodeState();
}

class _ViewQRCodeState extends State<ViewQRCode> {
  // ── Estado da URL ─────────────────────────────────────────────────────────
  final _urlCtrl      = TextEditingController(text: 'https://eatup.cardapio/restaurante');
  final _urlFocusNode = FocusNode();
  bool  _editandoUrl  = false;
  bool  _previewJson  = true;

  // ── QR Code ───────────────────────────────────────────────────────────────
  Uint8List? _qrBytes;
  bool       _loadingQr = false;
  String?    _qrErro;

  @override
  void initState() {
    super.initState();
    _gerarQR();
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    _urlFocusNode.dispose();
    super.dispose();
  }

  // ── Gera QR Code via API pública (goqr.me) ────────────────────────────────
  Future<void> _gerarQR() async {
    final url = _urlCtrl.text.trim();
    if (url.isEmpty) return;

    setState(() { _loadingQr = true; _qrErro = null; });

    try {
      final encoded = Uri.encodeComponent(url);
      final apiUrl  = 'https://api.qrserver.com/v1/create-qr-code/'
          '?size=300x300&format=png&ecc=M&color=1C1917&bgcolor=FFFFFF&data=$encoded';

      final response = await http.get(Uri.parse(apiUrl))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        setState(() { _qrBytes = response.bodyBytes; });
      } else {
        setState(() { _qrErro = 'Erro ao gerar QR Code (${response.statusCode})'; });
      }
    } catch (e) {
      setState(() { _qrErro = 'Sem conexão com a internet'; });
    } finally {
      setState(() { _loadingQr = false; });
    }
  }

  String get _preview => _previewJson
      ? widget.cardapioVM.previewJson(widget.produtos)
      : widget.cardapioVM.previewTxt(widget.produtos);

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // ── Coluna esquerda: QR + URL + exportação ────────────────────────
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                _buildUrlEditor(),
                const SizedBox(height: 24),
                _buildQRCard(),
                const SizedBox(height: 24),
                _buildExportCard(),
              ],
            ),
          ),
        ),

        // ── Coluna direita: preview JSON/TXT ──────────────────────────────
        Container(
          width: 340,
          decoration: const BoxDecoration(
            border: Border(left: BorderSide(color: AppColors.border)),
          ),
          child: _buildPreviewPanel(),
        ),
      ],
    );
  }

  // ── Editor de URL ─────────────────────────────────────────────────────────

  Widget _buildUrlEditor() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [
            Icon(Icons.link_rounded, size: 16, color: AppColors.orange),
            SizedBox(width: 6),
            Text('URL do cardápio virtual',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          ]),
          const SizedBox(height: 4),
          const Text(
            'O QR Code aponta para esta URL. '
                'Pode ser o link do seu site, hosting or IP local.',
            style: TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _urlCtrl,
                  focusNode: _urlFocusNode,
                  enabled: _editandoUrl,
                  style: const TextStyle(
                      fontSize: 13, fontFamily: 'monospace'),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: _editandoUrl
                        ? AppColors.orangeLight
                        : AppColors.bg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                          color: _editandoUrl
                              ? AppColors.orange
                              : AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                          color: AppColors.orange, width: 1.5),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    prefixIcon: const Icon(Icons.language,
                        size: 16, color: AppColors.muted),
                  ),
                  onSubmitted: (_) => _salvarUrl(),
                ),
              ),
              const SizedBox(width: 8),
              if (!_editandoUrl)
                OutlinedButton.icon(
                  onPressed: () {
                    setState(() => _editandoUrl = true);
                    Future.delayed(
                      const Duration(milliseconds: 50),
                          () => _urlFocusNode.requestFocus(),
                    );
                  },
                  icon: const Icon(Icons.edit_outlined, size: 15),
                  label: const Text('Editar'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.orangeDark,
                    side: const BorderSide(color: AppColors.orange),
                    visualDensity: VisualDensity.compact,
                  ),
                )
              else ...[
                FilledButton(
                  onPressed: _salvarUrl,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.orange,
                    visualDensity: VisualDensity.compact,
                  ),
                  child: const Text('Gerar QR'),
                ),
                const SizedBox(width: 6),
                OutlinedButton(
                  onPressed: () => setState(() => _editandoUrl = false),
                  style: OutlinedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    foregroundColor: AppColors.muted,
                  ),
                  child: const Text('Cancelar'),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  void _salvarUrl() {
    setState(() => _editandoUrl = false);
    _gerarQR();
  }

  // ── Card do QR Code ───────────────────────────────────────────────────────

  Widget _buildQRCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          // QR Code
          Container(
            width: 220, height: 220,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.orange, width: 3),
              borderRadius: BorderRadius.circular(12),
              color: Colors.white,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: _buildQRImage(),
            ),
          ),
          const SizedBox(height: 14),

          // URL exibida abaixo do QR
          Text(
            _urlCtrl.text,
            style: const TextStyle(
                fontSize: 11,
                color: AppColors.muted,
                fontFamily: 'monospace'),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 20),

          // Botões
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: _urlCtrl.text));
                  _snack('🔗 URL copiada!');
                },
                icon: const Icon(Icons.copy, size: 15),
                label: const Text('Copiar URL'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.orangeDark,
                  side: const BorderSide(color: AppColors.border),
                  visualDensity: VisualDensity.compact,
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: _qrBytes != null ? _baixarQR : null,
                icon: const Icon(Icons.download, size: 15),
                label: const Text('Baixar PNG'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.orange,
                  visualDensity: VisualDensity.compact,
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: _gerarQR,
                icon: _loadingQr
                    ? const SizedBox(
                    width: 12, height: 12,
                    child: CircularProgressIndicator(
                        strokeWidth: 1.5, color: AppColors.orange))
                    : const Icon(Icons.refresh, size: 15),
                label: const Text('Atualizar'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.orangeDark,
                  side: const BorderSide(color: AppColors.orange),
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQRImage() {
    if (_loadingQr) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppColors.orange, strokeWidth: 2),
            SizedBox(height: 10),
            Text('Gerando...', style: TextStyle(fontSize: 12, color: AppColors.muted)),
          ],
        ),
      );
    }
    if (_qrErro != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, color: AppColors.muted, size: 28),
              const SizedBox(height: 8),
              Text(_qrErro!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: AppColors.muted)),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _gerarQR,
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }
    if (_qrBytes != null) {
      return Image.memory(_qrBytes!, fit: BoxFit.contain);
    }
    return const SizedBox();
  }

  Future<void> _baixarQR() async {
    if (_qrBytes == null) return;
    try {
      final path = await _salvarArquivoBinario(
        'qrcode_cardapio.png', _qrBytes!,
      );
      _snack('✅ QR Code salvo em: $path');
    } catch (e) {
      _snack('Erro ao salvar: $e');
    }
  }

  Future<String> _salvarArquivoBinario(String nome, Uint8List bytes) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$nome');
    await file.writeAsBytes(bytes);
    return file.path;
  } 

  // ── Card de exportação ────────────────────────────────────────────────────

  Widget _buildExportCard() {
    final vm = widget.cardapioVM;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [
            Icon(Icons.upload_file_outlined, size: 16, color: AppColors.orange),
            SizedBox(width: 6),
            Text('Exportar cardápio',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          ]),
          const SizedBox(height: 4),
          const Text(
            'Salve JSON para o site ou TXT para impressão. '
                'O JSON é consumido pelo cardapio.html.',
            style: TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 14),

          if (vm.status == ExportStatus.success)
            _StatusBanner(
              cor: AppColors.greenLight,
              corBorda: AppColors.green,
              icone: Icons.check_circle_outline,
              corIcone: AppColors.green,
              texto: 'Salvo em:\n${vm.ultimoPathSalvo}',
            ),
          if (vm.status == ExportStatus.error)
            _StatusBanner(
              cor: AppColors.redLight,
              corBorda: AppColors.red,
              icone: Icons.error_outline,
              corIcone: AppColors.red,
              texto: 'Erro: ${vm.erro}',
            ),
          if (vm.status == ExportStatus.success ||
              vm.status == ExportStatus.error)
            const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _ExportBtn(
                  icone: Icons.data_object,
                  label: 'Salvar JSON',
                  sublabel: 'Para o site',
                  loading: vm.status == ExportStatus.loading,
                  onTap: () async {
                    await vm.exportarJson(widget.produtos);
                    if (mounted && vm.status == ExportStatus.success) {
                      _snack('✅ cardapio.json salvo!');
                    }
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ExportBtn(
                  icone: Icons.text_snippet_outlined,
                  label: 'Salvar TXT',
                  sublabel: 'Para impressão',
                  loading: vm.status == ExportStatus.loading,
                  onTap: () async {
                    await vm.exportarTxt(widget.produtos);
                    if (mounted && vm.status == ExportStatus.success) {
                      _snack('✅ cardapio.txt salvo!');
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Preview panel ─────────────────────────────────────────────────────────

  Widget _buildPreviewPanel() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border))),
          child: Row(
            children: [
              const Text('Preview do arquivo',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const Spacer(),
              _ToggleChip(
                label: 'JSON',
                active: _previewJson,
                onTap: () => setState(() => _previewJson = true),
              ),
              const SizedBox(width: 6),
              _ToggleChip(
                label: 'TXT',
                active: !_previewJson,
                onTap: () => setState(() => _previewJson = false),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.copy, size: 16),
                tooltip: 'Copiar',
                visualDensity: VisualDensity.compact,
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: _preview));
                  _snack('Copiado!');
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(14),
            child: SelectableText(
              _preview,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 11,
                color: AppColors.muted,
                height: 1.6,
              ),
            ),
          ),
        ),
        Container(
          decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border))),
          padding: const EdgeInsets.all(14),
          constraints: const BoxConstraints(maxHeight: 220),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Cardápio atual',
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      color: AppColors.muted)),
              const SizedBox(height: 8),
              Expanded(
                child: ListView(
                  children: _buildCategoriasPrev(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildCategoriasPrev() {
    final cats = widget.produtos.map((p) => p.categoria).toSet().toList()
      ..sort();
    return cats.map((cat) {
      final prods =
      widget.produtos.where((p) => p.categoria == cat).toList();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(cat.toUpperCase(),
                style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.6,
                    color: AppColors.orange)),
          ),
          ...prods.map((p) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                Expanded(
                    child: Text(p.nome,
                        style: const TextStyle(fontSize: 12))),
                Text(AppFormatters.formatCurrency(p.preco),
                    style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        color: AppColors.orangeDark,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          )),
          const SizedBox(height: 4),
        ],
      );
    }).toList();
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }
}

class _StatusBanner extends StatelessWidget {
  final Color cor, corBorda, corIcone;
  final IconData icone;
  final String texto;
  const _StatusBanner({
    required this.cor, required this.corBorda,
    required this.icone, required this.corIcone,
    required this.texto,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: cor,
        border: Border.all(color: corBorda.withOpacity(0.4)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, color: corIcone, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(texto,
                style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          ),
        ],
      ),
    );
  }
}

class _ExportBtn extends StatelessWidget {
  final IconData icone;
  final String label, sublabel;
  final bool loading;
  final VoidCallback onTap;
  const _ExportBtn({
    required this.icone, required this.label,
    required this.sublabel, required this.loading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: loading ? null : onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.orangeLight,
          border: Border.all(color: AppColors.orangeMid),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            loading
                ? const SizedBox(
                width: 20, height: 20,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: AppColors.orange))
                : Icon(icone, color: AppColors.orangeDark, size: 22),
            const SizedBox(height: 8),
            Text(label,
                style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: AppColors.orangeDark)),
            Text(sublabel,
                style:
                const TextStyle(fontSize: 11, color: AppColors.muted)),
          ],
        ),
      ),
    );
  }
}

class _ToggleChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _ToggleChip(
      {required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding:
        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: active ? AppColors.orange : AppColors.bg,
          border: Border.all(
              color: active ? AppColors.orangeDark : AppColors.border),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : AppColors.muted,
          ),
        ),
      ),
    );
  }
}
