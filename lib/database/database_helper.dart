import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/destination.dart';

class DatabaseHelper {
  // Singleton: satu instance database
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  // Membuka database
  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('wisata_semarang.db');
    return _database!;
  }

  // Menentukan lokasi database
  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  // Membuat tabel dan memasukkan data awal
  Future<void> _createDB(Database db, int version) async {
    // Membuat tabel destinations
    await db.execute('''
      CREATE TABLE destinations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        description TEXT NOT NULL,
        location TEXT NOT NULL,
        hours TEXT NOT NULL,
        ticket TEXT NOT NULL,
        address TEXT NOT NULL,
        ticketPrice INTEGER NOT NULL,
        rating REAL NOT NULL,
        imagePath TEXT NOT NULL
      )
    ''');

    // Data awal wisata Semarang
    final batch = db.batch();

    final initialDestinations = [
      Destination(
        name: 'Lawang Sewu',
        category: 'Sejarah',
        description:
            'Lawang Sewu merupakan salah satu bangunan '
            'bersejarah yang menjadi ikon Kota Semarang. '
            'Bangunan ini terkenal dengan arsitektur kolonial '
            'yang megah serta memiliki banyak pintu dan jendela. '
            'Tempat ini cocok untuk menikmati wisata sejarah '
            'sekaligus berfoto dengan latar bangunan klasik.',
        location: 'Semarang Tengah',
        hours: 'Cek informasi terbaru',
        ticket: 'Cek tarif terbaru',
        address: 'Belum diisi',
        ticketPrice: 0,
        rating: 0.0,
        imagePath: 'asset/images/lawang sewu.jpg',
      ),

      Destination(
        name: 'Kota Lama',
        category: 'Sejarah',
        description:
            'Kota Lama Semarang merupakan kawasan bersejarah '
            'yang memiliki bangunan bergaya kolonial. '
            'Kawasan ini sering disebut sebagai Little Netherlands '
            'karena suasana arsitektur klasiknya. Pengunjung '
            'dapat berjalan santai, menikmati suasana kota, '
            'dan mengabadikan berbagai sudut bangunan.',
        location: 'Semarang Utara',
        hours: 'Area kawasan publik',
        ticket: 'Bervariasi sesuai tempat',
        address: 'Belum diisi',
        ticketPrice: 0,
        rating: 0.0,
        imagePath: 'asset/images/kota_lama.jpg',
      ),

      Destination(
        name: 'Sam Poo Kong',
        category: 'Budaya',
        description:
            'Sam Poo Kong merupakan tempat wisata sejarah '
            'dan budaya yang dikenal dengan bangunan klenteng '
            'berarsitektur khas Tionghoa. Tempat ini memiliki '
            'nilai sejarah yang erat dengan perjalanan '
            'Laksamana Cheng Ho di Semarang.',
        location: 'Semarang Barat',
        hours: 'Cek informasi terbaru',
        ticket: 'Cek tarif terbaru',
        address: 'Belum diisi',
        ticketPrice: 0,
        rating: 0.0,
        imagePath: 'asset/images/sampokong.jpg',
      ),

      Destination(
        name: 'Gunung Ungaran',
        category: 'Alam',
        description:
            'Gunung Ungaran merupakan destinasi wisata alam '
            'yang menawarkan udara sejuk dan pemandangan '
            'pegunungan. Tempat ini cocok untuk pengunjung '
            'yang menyukai kegiatan alam, pendakian, '
            'dan menikmati suasana jauh dari keramaian kota.',
        location: 'Kabupaten Semarang',
        hours: 'Sesuai jalur pendakian',
        ticket: 'Cek tarif terbaru',
        address: 'Belum diisi',
        ticketPrice: 0,
        rating: 0.0,
        imagePath: 'asset/images/ungaran.jpg',
      ),

      Destination(
        name: 'Curug Lawe',
        category: 'Alam',
        description:
            'Curug Lawe merupakan wisata air terjun yang '
            'menawarkan pemandangan alam hijau dan suasana '
            'yang menyegarkan. Perjalanan menuju lokasi '
            'menjadi pengalaman tersendiri bagi pengunjung '
            'yang menyukai petualangan alam.',
        location: 'Kabupaten Semarang',
        hours: 'Cek informasi terbaru',
        ticket: 'Cek tarif terbaru',
        address: 'Belum diisi',
        ticketPrice: 0,
        rating: 0.0,
        imagePath: 'asset/images/curug lawe.jpg',
      ),

      Destination(
        name: 'Curug Lawe Sicepit',
        category: 'Alam',
        description:
            'Curug Lawe Sicepit merupakan destinasi wisata '
            'alam dengan suasana asri dan pemandangan air '
            'terjun yang menarik. Tempat ini dapat menjadi '
            'pilihan untuk menikmati keindahan alam '
            'dan suasana yang lebih tenang.',
        location: 'Kabupaten Semarang',
        hours: 'Cek informasi terbaru',
        ticket: 'Cek tarif terbaru',
        address: 'Belum diisi',
        ticketPrice: 0,
        rating: 0.0,
        imagePath: 'asset/images/curug lawe sicepit.jpg',
      ),
    ];

    // Memasukkan seluruh data awal ke database
    for (final destination in initialDestinations) {
      batch.insert('destinations', destination.toMap());
    }

    await batch.commit(noResult: true);
  }

  // CREATE: Menambahkan data
  Future<int> insertDestination(Destination destination) async {
    final db = await database;
    return await db.insert('destinations', destination.toMap());
  }

  // READ: Mengambil semua data

  Future<List<Destination>> getAllDestinations() async {
    final db = await database;
    final result = await db.query('destinations', orderBy: 'id DESC');
    return result.map((map) {
      return Destination.fromMap(map);
    }).toList();
  }

  // READ: Mengambil data berdasarkan ID

  Future<Destination?> getDestinationById(int id) async {
    final db = await database;

    final result = await db.query(
      'destinations',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (result.isNotEmpty) {
      return Destination.fromMap(result.first);
    }

    return null;
  }

  // UPDATE: Mengubah data

  Future<int> updateDestination(Destination destination) async {
    final db = await database;
    return await db.update(
      'destinations',
      destination.toMap(),
      where: 'id = ?',
      whereArgs: [destination.id],
    );
  }

  // DELETE: Menghapus data

  Future<int> deleteDestination(int id) async {
    final db = await database;
    return await db.delete('destinations', where: 'id = ?', whereArgs: [id]);
  }
}
