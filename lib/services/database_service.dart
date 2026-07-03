import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/report.dart';

/// Singleton wrapper around a local SQLite database that stores
/// all community-submitted driver reports on-device.
///
/// Note: this is LOCAL/on-device storage only. For a real multi-user
/// deployment you'd replace this with a proper backend (with auth,
/// moderation, and abuse reporting) — see the README notes.
class DatabaseService {
  DatabaseService._internal();
  static final DatabaseService instance = DatabaseService._internal();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'amisafe.db');

    return openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE reports (
            id TEXT PRIMARY KEY,
            driverFirstName TEXT NOT NULL,
            driverSurname TEXT NOT NULL,
            plateNumber TEXT NOT NULL,
            vehicleMake TEXT NOT NULL DEFAULT '',
            vehicleModel TEXT NOT NULL DEFAULT '',
            vehicleColour TEXT NOT NULL DEFAULT '',
            platformService TEXT NOT NULL,
            category TEXT NOT NULL,
            description TEXT NOT NULL,
            reporterContact TEXT,
            dateReported TEXT NOT NULL
          )
        ''');
        await db.execute(
            'CREATE INDEX idx_driver_lookup ON reports(driverSurname, plateNumber)');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
              "ALTER TABLE reports ADD COLUMN vehicleMake TEXT NOT NULL DEFAULT ''");
          await db.execute(
              "ALTER TABLE reports ADD COLUMN vehicleModel TEXT NOT NULL DEFAULT ''");
          await db.execute(
              "ALTER TABLE reports ADD COLUMN vehicleColour TEXT NOT NULL DEFAULT ''");
        }
      },
    );
  }

  Future<void> insertReport(Report report) async {
    final db = await database;
    await db.insert(
      'reports',
      report.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Searches by any combination of first name, surname, and plate number.
  /// All provided fields are matched with case-insensitive partial matching,
  /// except plate number which is matched more strictly (normalized, no spaces).
  Future<List<Report>> searchReports({
    String? firstName,
    String? surname,
    String? plateNumber,
  }) async {
    final db = await database;

    final whereClauses = <String>[];
    final whereArgs = <String>[];

    if (firstName != null && firstName.trim().isNotEmpty) {
      whereClauses.add('LOWER(driverFirstName) LIKE ?');
      whereArgs.add('%${firstName.trim().toLowerCase()}%');
    }
    if (surname != null && surname.trim().isNotEmpty) {
      whereClauses.add('LOWER(driverSurname) LIKE ?');
      whereArgs.add('%${surname.trim().toLowerCase()}%');
    }
    if (plateNumber != null && plateNumber.trim().isNotEmpty) {
      final normalized =
          plateNumber.trim().toUpperCase().replaceAll(' ', '');
      whereClauses.add('plateNumber LIKE ?');
      whereArgs.add('%$normalized%');
    }

    if (whereClauses.isEmpty) {
      // No filters provided: return nothing rather than dumping the
      // entire database — search should be intentional.
      return [];
    }

    final result = await db.query(
      'reports',
      where: whereClauses.join(' AND '),
      whereArgs: whereArgs,
      orderBy: 'dateReported DESC',
    );

    return result.map((row) => Report.fromMap(row)).toList();
  }

  Future<List<Report>> getAllReports() async {
    final db = await database;
    final result = await db.query('reports', orderBy: 'dateReported DESC');
    return result.map((row) => Report.fromMap(row)).toList();
  }

  Future<void> deleteReport(String id) async {
    final db = await database;
    await db.delete('reports', where: 'id = ?', whereArgs: [id]);
  }

  /// Groups a flat list of reports into per-driver summaries,
  /// matching on surname + plate number as the driver identity key.
  List<DriverSummary> groupByDriver(List<Report> reports) {
    final Map<String, List<Report>> grouped = {};
    for (final r in reports) {
      final key = '${r.driverSurname.toLowerCase()}|${r.plateNumber}';
      grouped.putIfAbsent(key, () => []).add(r);
    }
    return grouped.values.map((list) {
      final first = list.first;
      return DriverSummary(
        driverFirstName: first.driverFirstName,
        driverSurname: first.driverSurname,
        plateNumber: first.plateNumber,
        reports: list,
      );
    }).toList()
      ..sort((a, b) => b.reportCount.compareTo(a.reportCount));
  }
}
