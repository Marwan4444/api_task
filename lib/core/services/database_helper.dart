import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../../../features/repos/data/models/repo_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('repos_cache.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE repositories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT UNIQUE,
        description TEXT,
        ownerName TEXT,
        fork INTEGER,
        repoUrl TEXT,
        ownerUrl TEXT
      )
    ''');
  }

  Future<void> insertRepos(List<RepoModel> repos) async {
    final db = await instance.database;
    final batch = db.batch();
    for (var repo in repos) {
      batch.insert(
        'repositories',
        repo.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<RepoModel>> getAllRepos() async {
    final db = await instance.database;
    final result = await db.query('repositories', orderBy: 'id ASC');
    return result.map((json) => RepoModel.fromMap(json)).toList();
  }

  Future<List<RepoModel>> getReposPaged(int limit, int offset) async {
    final db = await instance.database;
    final result = await db.query(
      'repositories',
      orderBy: 'id ASC',
      limit: limit,
      offset: offset,
    );
    return result.map((json) => RepoModel.fromMap(json)).toList();
  }

  Future<void> clearRepos() async {
    final db = await instance.database;
    await db.delete('repositories');
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
