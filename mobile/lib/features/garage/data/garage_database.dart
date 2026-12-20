
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/vehicle.dart';

class GarageDatabase {
  GarageDatabase._();

  static final GarageDatabase instance = GarageDatabase._();

  static const String _databaseName = 'motora.db';
  static const int _databaseVersion = 2;

  static const String _tableName = 'vehicles';
  static const String _photosTableName = 'vehicle_photos';

  static const int maxPhotosPerVehicle = 10;

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    final databasePath = await getDatabasesPath();
    final path = join(databasePath, _databaseName);

    _database = await openDatabase(
      path,
      version: _databaseVersion,

      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },

      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            brand TEXT NOT NULL,
            model TEXT NOT NULL,
            year INTEGER NOT NULL,
            generation TEXT NOT NULL DEFAULT '',
            vin TEXT NOT NULL DEFAULT '',
            licensePlate TEXT NOT NULL DEFAULT '',
            engineType TEXT NOT NULL DEFAULT '',
            engineVolume REAL NOT NULL DEFAULT 0,
            horsepower INTEGER NOT NULL DEFAULT 0,
            transmission TEXT NOT NULL DEFAULT '',
            drive TEXT NOT NULL DEFAULT '',
            mileage INTEGER NOT NULL DEFAULT 0,
            engineHours INTEGER NOT NULL DEFAULT 0,
            isActive INTEGER NOT NULL DEFAULT 0
          )
        ''');

        await _createPhotosTable(db);
      },

      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createPhotosTable(db);
        }
      },
    );

    return _database!;
  }

  static Future<void> _createPhotosTable(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE $_photosTableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        vehicleId INTEGER NOT NULL,
        imagePath TEXT NOT NULL,
        position INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (vehicleId)
          REFERENCES $_tableName (id)
          ON DELETE CASCADE
      )
    ''');
  }

  // Получение всех автомобилей
  Future<List<Vehicle>> getVehicles() async {
    final db = await database;

    final result = await db.query(
      _tableName,
      orderBy: 'isActive DESC, id DESC',
    );

    return result.map(Vehicle.fromMap).toList();
  }

  // Добавление автомобиля
  Future<int> insertVehicle(Vehicle vehicle) async {
    final db = await database;

    return db.insert(
      _tableName,
      vehicle.toMap()..remove('id'),
    );
  }

  // Редактирование автомобиля
  Future<int> updateVehicle(Vehicle vehicle) async {
    if (vehicle.id == null) {
      throw ArgumentError('У автомобиля отсутствует ID');
    }

    final db = await database;

    return db.update(
      _tableName,
      vehicle.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [vehicle.id],
    );
  }

  // Удаление автомобиля
  Future<void> deleteVehicle(int id) async {
    final db = await database;

    await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Выбор активного автомобиля
  Future<void> setActiveVehicle(int id) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.update(
        _tableName,
        {'isActive': 0},
      );

      await txn.update(
        _tableName,
        {'isActive': 1},
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  // Получение фотографий автомобиля.
  // Первая фотография в списке является главной.
  Future<List<String>> getVehiclePhotos(int vehicleId) async {
    final db = await database;

    final result = await db.query(
      _photosTableName,
      columns: ['imagePath'],
      where: 'vehicleId = ?',
      whereArgs: [vehicleId],
      orderBy: 'position ASC, id ASC',
    );

    return result
        .map((row) => row['imagePath'] as String)
        .toList();
  }

  // Добавление фотографии автомобиля.
  // Новая фотография добавляется в конец списка.
  Future<int> addVehiclePhoto(
    int vehicleId,
    String imagePath,
  ) async {
    final db = await database;

    return db.transaction((txn) async {
      final photos = await txn.query(
        _photosTableName,
        columns: ['id'],
        where: 'vehicleId = ?',
        whereArgs: [vehicleId],
      );

      if (photos.length >= maxPhotosPerVehicle) {
        throw Exception(
          'Можно добавить не более $maxPhotosPerVehicle фотографий',
        );
      }

      return txn.insert(
        _photosTableName,
        {
          'vehicleId': vehicleId,
          'imagePath': imagePath,
          'position': photos.length,
        },
      );
    });
  }

  // Удаление фотографии.
  // После удаления порядок фотографий обновляется.
  Future<void> deleteVehiclePhoto(
    int vehicleId,
    String imagePath,
  ) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.delete(
        _photosTableName,
        where: 'vehicleId = ? AND imagePath = ?',
        whereArgs: [vehicleId, imagePath],
      );

      final photos = await txn.query(
        _photosTableName,
        columns: ['id'],
        where: 'vehicleId = ?',
        whereArgs: [vehicleId],
        orderBy: 'position ASC, id ASC',
      );

      for (var i = 0; i < photos.length; i++) {
        await txn.update(
          _photosTableName,
          {'position': i},
          where: 'id = ?',
          whereArgs: [photos[i]['id']],
        );
      }
    });
  }
}
