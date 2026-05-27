import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static Future<Database> database() async {
    return openDatabase(
      join(await getDatabasesPath(), 'tarefas.db'),
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },

      onCreate: (db, version) async {
        await _criarSchema(db);
      },

      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            'ALTER TABLE tarefas ADD COLUMN observacao TEXT NOT NULL DEFAULT ""',
          );
        }
      },

      version: 2,
    );
  }

  static Future<void> _criarSchema(Database db) async {
    await db.execute('''
          CREATE TABLE tipos(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nome TEXT
          )
        ''');

    await db.execute('''
          CREATE TABLE tarefas(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            descricao TEXT,
            observacao TEXT,
            tipo_id INTEGER,
            data_inicio TEXT,
            data_final TEXT,
            FOREIGN KEY(tipo_id) REFERENCES tipos(id)
            ON DELETE CASCADE
          )
        ''');
  }
}