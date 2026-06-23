import 'dart:math';
import 'package:flutter/material.dart';
import '../../domain/entities/mesa.dart';
import '../../domain/repositories/mesa_repository.dart';

class GerarQRCodeViewModel extends ChangeNotifier {
  final MesaRepository _mesaRepository;
  
  List<Mesa> _mesas = [];
  bool _isLoading = false;

  GerarQRCodeViewModel(this._mesaRepository);

  // Getters
  List<Mesa> get mesas => _mesas;
  bool get isLoading => _isLoading;

  Future<void> inicializar() async {
    _setLoading(true);
    try {
      _mesas = await _mesaRepository.listarMesas();
    } catch (e) {
      debugPrint('Erro ao carregar mesas: $e');
    }
    _setLoading(false);
  }

  Future<void> gerarQRCodesFaltantes(int quantidadeTotal) async {
    _setLoading(true);
    final novasMesas = <Mesa>[];
    
    for (int i = 1; i <= quantidadeTotal; i++) {
      final mesaExiste = _mesas.any((m) => m.numero == i);
      if (!mesaExiste) {
        final mesa = Mesa(
          numero: i,
          token: _gerarTokenSeguro(),
          criada: DateTime.now(),
        );
        novasMesas.add(mesa);
        await _mesaRepository.criarMesa(mesa);
      }
    }

    if (novasMesas.isNotEmpty) {
      _mesas = await _mesaRepository.listarMesas();
      notifyListeners();
    }
    _setLoading(false);
  }

  String _gerarTokenSeguro() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    final rnd = Random();
    return String.fromCharCodes(Iterable.generate(
      16, (_) => chars.codeUnitAt(rnd.nextInt(chars.length))
    ));
  }

  String construirUrlMesa(Mesa mesa) {
    return 'app://menu/mesa/${mesa.numero}/token/${mesa.token}';
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
