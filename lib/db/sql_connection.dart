import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import '../models/aspirasi.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('aspirasi_db.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final Directory directory = await getApplicationDocumentsDirectory();
    final path = join(directory.path, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE aspirasi(
        id INTEGER PRIMARY KEY AUTOINCREMENT, 
        nama_mahasiswa TEXT, 
        fakultas TEXT,
        jurusan TEXT,
        aspirasi TEXT,
        status TEXT
      )
    ''');
  }

  Future<void> insertAspirasi(Aspirasi aspirasi) async {
    final db = await instance.database;
    await db.insert(
      'aspirasi',
      aspirasi.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Aspirasi>> getAspirasi() async {
    final db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query('aspirasi');
    return List.generate(maps.length, (i) => Aspirasi.fromMap(maps[i]));
  }

  Future<void> updateAspirasi(Aspirasi aspirasi) async {
    final db = await instance.database;
    await db.update(
      'aspirasi',
      aspirasi.toMap(),
      where: 'id = ?',
      whereArgs: [aspirasi.id],
    );
  }

  Future<void> deleteAspirasi(int id) async {
    final db = await instance.database;
    await db.delete('aspirasi', where: 'id = ?', whereArgs: [id]);
  }
}
