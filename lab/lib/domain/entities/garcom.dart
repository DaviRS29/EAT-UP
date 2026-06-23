class Garcom {
  final String id;
  final String nome;
  final String codigo;

  const Garcom({
    required this.id,
    required this.nome,
    required this.codigo,
  });

  String get iniciais {
    final nomeTrim = nome.trim();
    if (nomeTrim.isEmpty) return '??';
    
    final partes = nomeTrim.split(' ');
    if (partes.length >= 2 && partes[0].isNotEmpty && partes[1].isNotEmpty) {
      return '${partes[0][0]}${partes[1][0]}'.toUpperCase();
    }
    
    return nomeTrim.length >= 2 
        ? nomeTrim.substring(0, 2).toUpperCase() 
        : nomeTrim.toUpperCase();
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'nome': nome,
        'codigo': codigo,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Garcom && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
