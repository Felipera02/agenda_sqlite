import 'package:agenda_sqlite/database/database_helper.dart';
import 'package:agenda_sqlite/models/tarefa.dart';
import 'package:sqflite/sqflite.dart';

class TarefaRepository {
  Future<void> criarTarefa(Tarefa tarefa) async {
    final db = await DatabaseHelper.database();
    final valores = tarefa.toMap();
    valores.remove('id');

    await db.insert(
      'tarefas',
      valores,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Tarefa>> obterTarefas() async {
    final db = await DatabaseHelper.database();

    final List<Map<String, Object?>> tarefaMaps = await db.query(
      'tarefas',
      orderBy: 'data_inicio ASC',
    );

    return [
      for (final {
            'id': id as int,
            'descricao': descricao as String,
            'observacao': observacao as String,
            'data_inicio': dataInicio as String,
            'data_final': dataFinal as String,
            'tipo_id': tipoId as int,
          }
          in tarefaMaps)
        Tarefa(
          id: id,
          descricao: descricao,
          observacao: observacao,
          dataInicio: DateTime.parse(dataInicio),
          dataFinal: DateTime.parse(dataFinal),
          tipoId: tipoId,
        ),
    ];
  }

  Future<void> editarTarefa(Tarefa tarefa) async {
    final db = await DatabaseHelper.database();

    await db.update(
      'tarefas',
      tarefa.toMap(),
      where: 'id = ?',
      whereArgs: [tarefa.id],
    );
  }

  Future<void> deletarTarefa(Tarefa tarefa) async {
    final db = await DatabaseHelper.database();

    await db.delete('tarefas', where: 'id = ?', whereArgs: [tarefa.id]);
  }
}
