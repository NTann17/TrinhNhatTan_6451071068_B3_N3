import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../models/profile_model.dart';

class ProfileLocalDataSource {
  static const String _databaseName = 'job_finder.db';
  static const int _databaseVersion = 1;
  static const String _tableProfiles = 'profiles';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    final databasesPath = await getDatabasesPath();
    final dbPath = path.join(databasesPath, _databaseName);

    _database = await openDatabase(
      dbPath,
      version: _databaseVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableProfiles (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            full_name TEXT NOT NULL,
            email TEXT NOT NULL,
            about_me TEXT NOT NULL,
            work_experience TEXT NOT NULL,
            education TEXT NOT NULL,
            language TEXT NOT NULL,
            appreciation TEXT NOT NULL,
            skills_json TEXT NOT NULL,
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL
          )
        ''');
      },
    );

    return _database!;
  }

  Future<ProfileModel?> getFirstProfile() async {
    final db = await database;
    final rows = await db.query(_tableProfiles, limit: 1);

    if (rows.isEmpty) {
      return null;
    }

    return ProfileModel.fromMap(rows.first);
  }

  Future<ProfileModel> insertProfile(ProfileModel profile) async {
    final db = await database;
    final map = profile.toMap()..remove('id');
    final id = await db.insert(_tableProfiles, map);

    return ProfileModel.fromEntity(profile.copyWith(id: id));
  }

  Future<ProfileModel> updateProfile(ProfileModel profile) async {
    final db = await database;
    final profileId = profile.id;

    if (profileId == null) {
      throw ArgumentError('Profile id is required for update.');
    }

    await db.update(
      _tableProfiles,
      profile.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [profileId],
    );

    return profile;
  }

  Future<void> deleteProfile(int id) async {
    final db = await database;
    await db.delete(
      _tableProfiles,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
