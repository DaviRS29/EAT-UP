import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../domain/entities/mesa.dart';
import '../viewmodels/gerar_qrcode_viewmodel.dart';

class GerarQRCodeScreen extends StatefulWidget {
  final GerarQRCodeViewModel viewModel;
  final int quantidadeMesas;

  const GerarQRCodeScreen({
    super.key,
    required this.viewModel,
    required this.quantidadeMesas,
  });

  @override
  State<GerarQRCodeScreen> createState() => _GerarQRCodeScreenState();
}

class _GerarQRCodeScreenState extends State<GerarQRCodeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.viewModel.inicializar();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            backgroundColor: AppColors.orange,
            foregroundColor: Colors.white,
            title: const Text('Gerar QR Codes das Mesas'),
            elevation: 0,
          ),
          body: widget.viewModel.isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 16),
                    Expanded(
                      child: widget.viewModel.mesas.isEmpty
                          ? _buildEmptyState()
                          : _buildListaMesas(),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Status dos QR Codes',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Mesas Configuradas',
                      style: TextStyle(fontSize: 12, color: AppColors.muted)),
                  Text(
                    '${widget.viewModel.mesas.length}/${widget.quantidadeMesas}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.orange,
                    ),
                  ),
                ],
              ),
              if (widget.viewModel.mesas.length < widget.quantidadeMesas)
                ElevatedButton.icon(
                  onPressed: () => widget.viewModel
                      .gerarQRCodesFaltantes(widget.quantidadeMesas),
                  icon: const Icon(Icons.qr_code, color: Colors.white),
                  label: const Text('Gerar Faltantes',
                      style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.orange,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.qr_code_2, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text('Nenhum QR Code gerado',
              style: TextStyle(fontSize: 16, color: AppColors.muted)),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () =>
                widget.viewModel.gerarQRCodesFaltantes(widget.quantidadeMesas),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.orange,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            ),
            child: const Text('Gerar QR Codes',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildListaMesas() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: widget.viewModel.mesas.length,
      itemBuilder: (context, i) {
        final mesa = widget.viewModel.mesas[i];
        return _CartaoMesa(
          mesa: mesa,
          urlQRCode: widget.viewModel.construirUrlMesa(mesa),
        );
      },
    );
  }
}

class _CartaoMesa extends StatelessWidget {
  final Mesa mesa;
  final String urlQRCode;

  const _CartaoMesa({required this.mesa, required this.urlQRCode});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: AppColors.orangeLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  '${mesa.numero}',
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.orangeDark),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Token de Acesso',
                      style: TextStyle(fontSize: 10, color: AppColors.muted)),
                  Text(
                    mesa.token,
                    style: const TextStyle(
                        fontSize: 13,
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.copy, color: AppColors.orange, size: 20),
              tooltip: 'Copiar URL',
              onPressed: () {
                Clipboard.setData(ClipboardData(text: urlQRCode));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('URL copiada!')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
