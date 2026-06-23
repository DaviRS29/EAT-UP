import 'package:flutter/material.dart';
import '../../domain/entities/garcom.dart';
import '../../domain/repositories/i_repositories.dart';

class GarcomViewModel extends ChangeNotifier {
  final IGarcomRepository _repo;
  List<Garcom> _garcons = [];

  GarcomViewModel(this._repo) {
    carregarGarcons();
  }

  List<Garcom> get garcons => _garcons;

  Future<void> carregarGarcons() async {
    _garcons = await _repo.listarTodos();
    notifyListeners();
  }

  Future<void> adicionar(String nome, String codigo) async {
    final codigoFinal = codigo.isEmpty
        ? 'G${(_garcons.length + 1).toString().padLeft(3, '0')}'
        : codigo;
    await _repo.adicionar(Garcom(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      nome: nome,
      codigo: codigoFinal,
    ));
    await carregarGarcons();
  }

  Future<void> remover(String id) async {
    await _repo.remover(id);
    await carregarGarcons();
  }

  int mesasAtivas(List<dynamic> comandas, String garcomId) {
    return comandas
        .where((c) => c.garcom?.id == garcomId && c.estaAberta)
        .length;
  }
}
