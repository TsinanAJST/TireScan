import 'package:mongo_dart/mongo_dart.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../features/logbook/models/logbook_model.dart';
import '../helpers/log_helper.dart';

class MongoService {
  static final MongoService _instance = MongoService._internal();
  Db? _db;
  DbCollection? _collection;
  final String _source = "mongo_service.dart";

  factory MongoService() => _instance;
  MongoService._internal();

  /// Fungsi internal untuk memastikan koneksi database aktif
  Future<DbCollection> _getSafeCollection() async {
    if (_db == null || !_db!.isConnected || _collection == null) {
      await connect();
    }
    return _collection!;
  }

  /// Menghubungkan aplikasi ke MongoDB Atlas
  Future<void> connect() async {
    try {
      final dbUri = dotenv.env['MONGODB_URI'];
      if (dbUri == null) throw Exception("MONGODB_URI tidak ditemukan di file .env");

      _db = await Db.create(dbUri);
      // Timeout 15 detik untuk mencegah aplikasi hang jika internet sangat lambat
      await _db!.open().timeout(const Duration(seconds: 15));
      
      // DIUBAH: Menggunakan nama collection 'inspections' untuk database tyrescan_db
      _collection = _db!.collection('inspections');

      await LogHelper.writeLog("DATABASE: Terhubung ke MongoDB Atlas (tyrescan_db)", source: _source);
    } catch (e) {
      await LogHelper.writeLog("DATABASE: Gagal Koneksi - $e", source: _source, level: 1);
      rethrow;
    }
  }

  /// READ: Mengambil data dari Cloud berdasarkan Identitas Kelompok (Collaborative)
  Future<List<LogbookModel>> getLogs(String teamId) async {
    try {
      final collection = await _getSafeCollection();

      // Filter: Hanya ambil dokumen yang teamId-nya cocok dengan teamId user yang login
      final List<Map<String, dynamic>> data = await collection
          .find(where.eq('teamId', teamId))
          .toList();

      await LogHelper.writeLog("INFO: Berhasil mengambil ${data.length} data untuk tim $teamId", level: 3);
      
      return data.map((json) => LogbookModel.fromMap(json)).toList();
    } catch (e) {
      await LogHelper.writeLog("ERROR: Gagal Fetch data Cloud - $e", level: 1);
      return [];
    }
  }

  /// CREATE: Menambah data baru ke Cloud
  Future<void> insertLog(LogbookModel log) async {
    try {
      final collection = await _getSafeCollection();
      await collection.insertOne(log.toMap());
    } catch (e) {
      rethrow;
    }
  }

  /// UPDATE: Memperbarui data berdasarkan ObjectId
  Future<void> updateLog(LogbookModel log) async {
    try {
      final collection = await _getSafeCollection();
      if (log.id != null) {
        await collection.replaceOne(
          where.id(ObjectId.fromHexString(log.id!)), 
          log.toMap()
        );
      }
    } catch (e) {
      rethrow;
    }
  }

  /// DELETE: Menghapus data dari Cloud
  Future<void> deleteLog(String id) async {
    try {
      final collection = await _getSafeCollection();
      await collection.remove(where.id(ObjectId.fromHexString(id)));
    } catch (e) {
      rethrow;
    }
  }

  /// Menutup koneksi database saat aplikasi tidak digunakan (Opsional)
  Future<void> close() async {
    if (_db != null) await _db!.close();
  }
}