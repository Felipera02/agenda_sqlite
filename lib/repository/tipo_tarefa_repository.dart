import 'package:agenda_sqlite/database/database_helper.dart';
import 'package:agenda_sqlite/models/tipo_tarefa.dart';
import 'package:sqflite/sqflite.dart';

class TipoTarefaRepository {
  Future<void> criarTipoTarefa(TipoTarefa tipoTarefa) async {
    final db = await DatabaseHelper.database();
    final valores = tipoTarefa.toMap();
    valores.remove('id');

    await db.insert(
      'tipos',
      valores,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<TipoTarefa>> obterTiposTarefa() async {
    final db = await DatabaseHelper.database();

    final List<Map<String, Object?>> tipoMaps = await db.query('tipos');

    return [
      for (final {
            'id': id as int,
            'nome': nome as String,
          } in tipoMaps)
        TipoTarefa(
          id: id,
          nome: nome,
        ),
    ];
  }

  Future<void> editarTipoTarefa(TipoTarefa tipoTarefa) async {
    final db = await DatabaseHelper.database();

    await db.update(
      'tipos',
      tipoTarefa.toMap(),
      where: 'id = ?',
      whereArgs: [tipoTarefa.id],
    );
  }

  Future<void> deletarTipoTarefa(TipoTarefa tipoTarefa) async {
    final db = await DatabaseHelper.database();

    await db.delete(
      'tipos',
      where: 'id = ?',
      whereArgs: [tipoTarefa.id],
    );
  }
}