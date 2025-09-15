import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('bbx.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 3, // <-- Bump version to 3
      onCreate: _createDB,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE magazine (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              part_id INTEGER NOT NULL,
              quantity INTEGER NOT NULL,
              FOREIGN KEY (part_id) REFERENCES parts(id)
            )
          ''');
        }
        if (oldVersion < 3) {
          // Add weight column to parts table
          await db.execute('ALTER TABLE parts ADD COLUMN weight REAL');
        }
      },
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE decks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE parts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        weight REAL
      )
    ''');
    await db.execute('''
      CREATE TABLE magazine (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        part_id INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        FOREIGN KEY (part_id) REFERENCES parts(id)
      )
    ''');
  }

  Future<int> insertDeck(String name) async {
    final db = await instance.database;
    return await db.insert('decks', {'name': name});
  }

  Future<List<Map<String, dynamic>>> getDecks() async {
    final db = await instance.database;
    return await db.query('decks');
  }
  
  Future<int> insertPart(String name, String type, [double? weight]) async {
    final db = await instance.database;
    return await db.insert('parts', {
      'name': name,
      'type': type,
      'weight': weight,
    });
  }

  Future<List<Map<String, dynamic>>> getParts() async {
    final db = await instance.database;
    return await db.query('parts');
  }

  Future<int> deletePart(int id) async {
    final db = await instance.database;
    return await db.delete('parts', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> addToMagazine(int partId, int quantity) async {
    final db = await instance.database;
    // Check if part already exists in magazine
    final existing = await db.query('magazine', where: 'part_id = ?', whereArgs: [partId]);
    if (existing.isNotEmpty) {
      // Update quantity
      final newQuantity = (existing.first['quantity'] as int) + quantity;
      return await db.update('magazine', {'quantity': newQuantity}, where: 'part_id = ?', whereArgs: [partId]);
    } else {
      // Insert new
      return await db.insert('magazine', {'part_id': partId, 'quantity': quantity});
    }
  }

  Future<List<Map<String, dynamic>>> getMagazineParts() async {
    final db = await instance.database;
    // Join with parts table to get part details
    return await db.rawQuery('''
      SELECT magazine.id, magazine.quantity, parts.name, parts.type, parts.id as part_id
      FROM magazine
      JOIN parts ON magazine.part_id = parts.id
    ''');
  }

  Future<int> removeFromMagazine(int magazineId) async {
    final db = await instance.database;
    return await db.delete('magazine', where: 'id = ?', whereArgs: [magazineId]);
  }

  Future<void> seedPartsIfNeeded() async {
    final db = await instance.database;
    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM parts'),
    );
    if (count == 0) {
      for (final part in beybladeXParts) {
        await insertPart(part['name'], part['type'], part['weight']);
      }
    }
  }

}

final List<Map<String, dynamic>> beybladeXParts = [
  {'name': 'Dran Sword', 'type': 'blade', 'weight': 13.5},
  {'name': 'Hells Scythe', 'type': 'blade', 'weight': 14.2},
  {'name': 'Wizard Arrow', 'type': 'blade', 'weight': 13.8},
  {'name': 'Shark Edge', 'type': 'blade', 'weight': 14.0},
  {'name': 'Phoenix Wing', 'type': 'blade', 'weight': 14.3},
  {'name': 'Knight Shield', 'type': 'blade', 'weight': 13.9},
  {'name': 'Cobalt Drake', 'type': 'blade', 'weight': 14.1},
  {'name': 'Leopard Claw', 'type': 'blade', 'weight': 14.0},
  {'name': 'Dragon King', 'type': 'blade', 'weight': 14.5},
  {'name': 'Viper Tail', 'type': 'blade', 'weight': 13.7},
  {'name': '3-60', 'type': 'ratchet', 'weight': 7.2},
  {'name': '4-60', 'type': 'ratchet', 'weight': 7.5},
  {'name': '5-60', 'type': 'ratchet', 'weight': 7.8},
  {'name': '4-80', 'type': 'ratchet', 'weight': 8.0},
  {'name': '5-80', 'type': 'ratchet', 'weight': 8.2},
  {'name': 'Ball', 'type': 'bit', 'weight': 6.1},
  {'name': 'Flat', 'type': 'bit', 'weight': 5.9},
  {'name': 'Point', 'type': 'bit', 'weight': 6.0},
  {'name': 'Needle', 'type': 'bit', 'weight': 6.2},
  {'name': 'Taper', 'type': 'bit', 'weight': 6.3},
  {'name': 'High Needle', 'type': 'bit', 'weight': 6.4},
  {'name': 'High Flat', 'type': 'bit', 'weight': 6.0},
  {'name': 'Core A', 'type': 'lock chip', 'weight': 1.2},
  {'name': 'Core B', 'type': 'lock chip', 'weight': 1.3},
  {'name': 'Core C', 'type': 'lock chip', 'weight': 1.2},
  {'name': 'Xtreme Gear', 'type': 'assist blade', 'weight': 2.5},
  {'name': 'Attack Assist', 'type': 'assist blade', 'weight': 2.7},
  {'name': 'Defense Assist', 'type': 'assist blade', 'weight': 2.8},
];