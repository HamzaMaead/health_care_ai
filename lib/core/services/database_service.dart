import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:convert';
import '../../features/models/reminder_model.dart';
import '../../features/models/biometric_reading_model.dart';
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
      version: 4, // Incremented version
      onCreate: _onCreate,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 4) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS biometric_readings(
              id TEXT PRIMARY KEY,
              userId TEXT,
              type TEXT,
              value TEXT,
              isAbnormal INTEGER,
              pulse TEXT,
              mealContext TEXT,
              measurementMethod TEXT,
              notes TEXT,
              timestamp TEXT
            )
          ''');
        }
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
    await db.execute('''
      CREATE TABLE biometric_readings(
        id TEXT PRIMARY KEY,
        userId TEXT,
        type TEXT,
        value TEXT,
        isAbnormal INTEGER,
        pulse TEXT,
        mealContext TEXT,
        measurementMethod TEXT,
        notes TEXT,
        timestamp TEXT
      )
    ''');
    AppLogger.info('SQLite Database created with reminders and biometric_readings tables');
  }

  // --- Reminders Operations ---

  Future<void> insertReminder(ReminderModel reminder) async {
    final db = await database;
    try {
      final map = reminder.toMap();
      map['id'] = reminder.id;
      map['isActive'] = reminder.isActive ? 1 : 0;
      if (map['extraData'] != null) {
        map['extraData'] = jsonEncode(map['extraData']);
      }

      await db.insert(
        'reminders',
        map,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      AppLogger.error('SQLite insert reminder error', e);
    }
  }

  Future<List<ReminderModel>> getRemindersByUser(String userId) async {
    final db = await database;
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        'reminders',
        where: 'userId = ?',
        whereArgs: [userId],
        orderBy: 'dateTime DESC',
      );

      return maps.map((map) {
        final transformedMap = Map<String, dynamic>.from(map);
        transformedMap['isActive'] = map['isActive'] == 1;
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
      AppLogger.error('SQLite select reminders error', e);
      return [];
    }
  }

  Future<void> updateReminder(ReminderModel reminder) async {
    await insertReminder(reminder);
  }

  Future<void> deleteReminder(String id) async {
    final db = await database;
    try {
      await db.delete('reminders', where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      AppLogger.error('SQLite delete reminder error', e);
    }
  }

  // --- Biometric Readings Operations ---

  Future<void> insertBiometricReading(BiometricReadingModel reading) async {
    final db = await database;
    try {
      final map = reading.toMap();
      map['id'] = reading.id;
      map['isAbnormal'] = reading.isAbnormal ? 1 : 0;
      
      await db.insert(
        'biometric_readings',
        map,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      AppLogger.error('SQLite insert biometric error', e);
    }
  }

  Future<List<BiometricReadingModel>> getBiometricReadingsByUser(String userId) async {
    final db = await database;
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        'biometric_readings',
        where: 'userId = ?',
        whereArgs: [userId],
        orderBy: 'timestamp DESC',
      );

      return maps.map((map) {
        final transformedMap = Map<String, dynamic>.from(map);
        transformedMap['isAbnormal'] = map['isAbnormal'] == 1;
        return BiometricReadingModel.fromMap(map['id'] as String, transformedMap);
      }).toList();
    } catch (e) {
      AppLogger.error('SQLite select biometric error', e);
      return [];
    }
  }

  Future<void> updateBiometricReading(BiometricReadingModel reading) async {
    await insertBiometricReading(reading);
  }

  Future<void> deleteBiometricReading(String id) async {
    final db = await database;
    try {
      await db.delete('biometric_readings', where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      AppLogger.error('SQLite delete biometric error', e);
    }
  }

  Future<void> clearAllTables() async {
    final db = await database;
    try {
      await db.delete('reminders');
      await db.delete('biometric_readings');
      AppLogger.info('SQLite Database cleared all tables successfully.');
    } catch (e) {
      AppLogger.error('SQLite clear all tables error', e);
    }
  }
}
