class TipoTarefa {
  final int id;
  final String nome;

  TipoTarefa({
    required this.id,
    required this.nome,
  });

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'nome': nome,
    };
  }

  @override
  String toString() {
    return '''TipoTarefa{
      id: $id, 
      nome: $nome
    }''';
  }
}