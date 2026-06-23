class Mesa {
  final int numero;
  final String token;
  final DateTime criada;
  final bool ativa;

  const Mesa({
    required this.numero,
    required this.token,
    required this.criada,
    this.ativa = true,
  });

  Mesa copyWith({
    int? numero,
    String? token,
    DateTime? criada,
    bool? ativa,
  }) {
    return Mesa(
      numero: numero ?? this.numero,
      token: token ?? this.token,
      criada: criada ?? this.criada,
      ativa: ativa ?? this.ativa,
    );
  }

  Map<String, dynamic> toMap() => {
        'numero': numero,
        'token': token,
        'criada': criada.toIso8601String(),
        'ativa': ativa,
      };

  factory Mesa.fromMap(Map<String, dynamic> map) => Mesa(
        numero: map['numero'] as int,
        token: map['token'] as String,
        criada: DateTime.parse(map['criada'] as String),
        ativa: map['ativa'] as bool? ?? true,
      );
}
