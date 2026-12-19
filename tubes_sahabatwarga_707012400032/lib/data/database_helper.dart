import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/laporan_model.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  late final Future<Database> _database = _openDatabase();

  Future<Database> get database => _database;

  Future<Database> _openDatabase() async {
    if (defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final databasePath = await getDatabasesPath();
    return openDatabase(
      join(databasePath, 'sahabat_warga.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE laporan (
            id TEXT PRIMARY KEY,
            judul TEXT NOT NULL,
            kategori TEXT NOT NULL,
            prioritas TEXT NOT NULL,
            status TEXT NOT NULL,
            polsek TEXT NOT NULL,
            alamat TEXT NOT NULL,
            deskripsi TEXT NOT NULL,
            tanggal TEXT NOT NULL,
            waktu TEXT NOT NULL,
            pelapor TEXT NOT NULL,
            notelp TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<void> seedReportsIfEmpty(List<LaporanModel> reports) async {
    final db = await database;
    await db.transaction((transaction) async {
      final result = await transaction.rawQuery('SELECT COUNT(*) FROM laporan');
      final count = Sqflite.firstIntValue(result) ?? 0;
      if (count == 0) {
        final batch = transaction.batch();
        for (final report in reports.reversed) {
          batch.insert('laporan', report.toMap());
        }
        await batch.commit(noResult: true);
      }
    });
  }

  Future<List<LaporanModel>> getReports() async {
    final db = await database;
    final rows = await db.query('laporan', orderBy: 'rowid DESC');
    return rows.map(LaporanModel.fromMap).toList();
  }

  Future<void> insertReport(LaporanModel report) async {
    final db = await database;
    await db.insert('laporan', report.toMap());
  }

  Future<int> updateReportStatus(String id, String status) async {
    final db = await database;
    return db.update(
      'laporan',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteReport(String id) async {
    final db = await database;
    return db.delete('laporan', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> resetReports(List<LaporanModel> reports) async {
    final db = await database;
    await db.transaction((transaction) async {
      final existingReports = await transaction.query(
        'laporan',
        columns: ['id'],
      );
      for (final report in existingReports) {
        await transaction.delete(
          'laporan',
          where: 'id = ?',
          whereArgs: [report['id']],
        );
      }
      final batch = transaction.batch();
      for (final report in reports.reversed) {
        batch.insert('laporan', report.toMap());
      }
      await batch.commit(noResult: true);
    });
  }
}
