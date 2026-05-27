class Tarefa {
  final int id;
  final String descricao;
  final String observacao;
  final DateTime dataInicio;
  final DateTime dataFinal;
  final int tipoId;

  Tarefa({
    required this.id,
    required this.descricao,
    required this.observacao,
    required this.dataInicio,
    required this.dataFinal,
    required this.tipoId
  });

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'descricao': descricao,
      'observacao': observacao,
      'data_inicio': dataInicio.toIso8601String(),
      'data_final': dataFinal.toIso8601String(),
      'tipo_id': tipoId,
      };
  }

  @override
  String toString(){
    return '''Tarefa{
      id: $id, 
      descricao: $descricao,
      observacao: $observacao,
      dataInicio: $dataInicio,
      dataFinal: $dataFinal,
      tipoId: $tipoId
    }''';
  }
}