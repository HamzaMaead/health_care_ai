import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:convert';
import '../../features/models/reminder_model.dart';
import '../utils/app_logger.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'healthy_care.db');

    return await openDatabase(
      path,
      version: 3,
      onCreate: _onCreate,
      onUpgrade: (db, oldVersion, newVersion) async {
        await db.execute('DROP TABLE IF EXISTS reminders');
        await _onCreate(db, newVersion);
      },
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE reminders(
        id TEXT PRIMARY KEY,
        userId TEXT,
        title TEXT,
        description TEXT,
        dateTime TEXT,
        isActive INTEGER,
        type TEXT,
        frequency TEXT,
        extraData TEXT
      )
    ''');
    AppLogger.info('SQLite Database created with reminders table');
  }

  // --- Reminders Operations ---

  Future<void> insertReminder(ReminderModel reminder) async {
    final db = await database;
    try {
      final map = reminder.toMap();
      map['id'] = reminder.id;
      map['isActive'] = reminder.isActive ? 1 : 0; // mapping bool to int
      if (map['extraData'] != null) {
        map['extraData'] = jsonEncode(map['extraData']);
      }

      await db.insert(
        'reminders',
        map,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      AppLogger.error('SQLite insert error', e);
    }
  }

  Future<List<ReminderModel>> getRemindersByUser(String userId) async {
    final db = await database;
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        'reminders',
        where: 'userId = ?',
        whereArgs: [userId],
        orderBy: 'dateTime DESC', // usually fetching most recent or closest
      );

      return maps.map((map) {
        final transformedMap = Map<String, dynamic>.from(map);
        transformedMap['isActive'] = map['isActive'] == 1; // back to bool
        if (transformedMap['extraData'] != null && transformedMap['extraData'] is String) {
          try {
            transformedMap['extraData'] = jsonDecode(transformedMap['extraData']);
          } catch (e) {
             transformedMap['extraData'] = null;
          }
        }
        return ReminderModel.fromMap(map['id'] as String, transformedMap);
      }).toList();
    } catch (e) {
      AppLogger.error('SQLite select error', e);
      return [];
    }
  }

  Future<void> updateReminder(ReminderModel reminder) async {
    final db = await database;
    try {
      final map = reminder.toMap();
      map['id'] = reminder.id;
      map['isActive'] = reminder.isActive ? 1 : 0;
      if (map['extraData'] != null) {
        map['extraData'] = jsonEncode(map['extraData']);
      }

      await db.update(
        'reminders',
        map,
        where: 'id = ?',
        whereArgs: [reminder.id],
      );
    } catch (e) {
      AppLogger.error('SQLite update error', e);
    }
  }

  Future<void> deleteReminder(String id) async {
    final db = await database;
    try {
      await db.delete(
        'reminders',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      AppLogger.error('SQLite delete error', e);
    }
  }

  Future<void> clearRemindersForUser(String userId) async {
    final db = await database;
    try {
      await db.delete(
        'reminders',
        where: 'userId = ?',
        whereArgs: [userId],
      );
    } catch (e) {
      AppLogger.error('SQLite clear user reminders error', e);
    }
  }

  Future<void> clearAllTables() async {
    final db = await database;
    try {
      await db.delete('reminders');
      AppLogger.info('SQLite Database cleared all reminders successfully.');
    } catch (e) {
      AppLogger.error('SQLite clear all tables error', e);
    }
  }
}
