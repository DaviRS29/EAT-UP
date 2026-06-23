import 'package:flutter/material.dart';
import '../../core/utils/file_helper.dart';
import '../../domain/entities/produto.dart';
import '../../domain/use_cases/exportar_cardapio_use_case.dart';

enum ExportStatus { idle, loading, success, error }

class CardapioViewModel extends ChangeNotifier {
  final _jsonUseCase = ExportarCardapioJsonUseCase();
  final _txtUseCase  = ExportarCardapioTxtUseCase();

  ExportStatus status = ExportStatus.idle;
  String? ultimoPathSalvo;
  String? erro;

  Future<void> exportarJson(
    List<Produto> produtos, {
    String nomeRestaurante = 'EatUP',
  }) async {
    await _exportar(
      conteudo: _jsonUseCase.execute(produtos, nomeRestaurante: nomeRestaurante),
      filename: 'cardapio.json',
    );
  }

  Future<void> exportarTxt(
    List<Produto> produtos, {
    String nomeRestaurante = 'EatUP',
  }) async {
    await _exportar(
      conteudo: _txtUseCase.execute(produtos, nomeRestaurante: nomeRestaurante),
      filename: 'cardapio.txt',
    );
  }

  String previewJson(List<Produto> produtos) =>
      _jsonUseCase.execute(produtos);

  String previewTxt(List<Produto> produtos) =>
      _txtUseCase.execute(produtos);

  Future<void> _exportar({
    required String conteudo,
    required String filename,
  }) async {
    status = ExportStatus.loading;
    erro = null;
    notifyListeners();

    try {
      ultimoPathSalvo = await FileHelper.saveToDocuments(filename, conteudo);
      status = ExportStatus.success;
    } catch (e) {
      erro = e.toString();
      status = ExportStatus.error;
    }
    notifyListeners();
  }

  void resetStatus() {
    status = ExportStatus.idle;
    notifyListeners();
  }
}
