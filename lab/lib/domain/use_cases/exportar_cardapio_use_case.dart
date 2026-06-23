import 'dart:convert';
import '../entities/produto.dart';

class ExportarCardapioJsonUseCase {
  String execute(List<Produto> produtos, {String nomeRestaurante = 'EatUP'}) {
    final categorias = _agruparPorCategoria(produtos);

    final payload = {
      'restaurante': nomeRestaurante,
      'gerado_em': DateTime.now().toIso8601String(),
      'versao': '1.0',
      'categorias': categorias.entries.map((entry) {
        return {
          'nome': entry.key,
          'itens': entry.value.map((p) => p.toMap()).toList(),
        };
      }).toList(),
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  Map<String, List<Produto>> _agruparPorCategoria(List<Produto> produtos) {
    final Map<String, List<Produto>> mapa = {};
    for (final p in produtos) {
      mapa.putIfAbsent(p.categoria, () => []).add(p);
    }
    return Map.fromEntries(
      mapa.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
  }
}

class ExportarCardapioTxtUseCase {
  String execute(List<Produto> produtos, {String nomeRestaurante = 'EatUP'}) {
    final agora = DateTime.now();
    final dataStr =
        '${agora.day.toString().padLeft(2, '0')}/${agora.month.toString().padLeft(2, '0')}/${agora.year} '
        '${agora.hour.toString().padLeft(2, '0')}:${agora.minute.toString().padLeft(2, '0')}';

    final buffer = StringBuffer();
    buffer.writeln('=' * 48);
    buffer.writeln('$nomeRestaurante — CARDÁPIO'.toUpperCase());
    buffer.writeln('Gerado em: $dataStr');
    buffer.writeln('=' * 48);

    final categorias = _agruparPorCategoria(produtos);

    for (final entry in categorias.entries) {
      buffer.writeln();
      buffer.writeln('[${entry.key.toUpperCase()}]');
      for (final p in entry.value) {
        final preco = 'R\$ ${p.preco.toStringAsFixed(2).replaceAll('.', ',')}';
        final dots = '.' * (46 - p.nome.length - preco.length).clamp(1, 46);
        buffer.writeln('${p.nome} $dots $preco');
      }
    }

    buffer.writeln();
    buffer.writeln('=' * 48);
    buffer.writeln('Total de itens: ${produtos.length}');

    return buffer.toString();
  }

  Map<String, List<Produto>> _agruparPorCategoria(List<Produto> produtos) {
    final Map<String, List<Produto>> mapa = {};
    for (final p in produtos) {
      mapa.putIfAbsent(p.categoria, () => []).add(p);
    }
    return Map.fromEntries(
      mapa.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
  }
}
