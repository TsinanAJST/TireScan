import 'dart:developer' as dev;
import 'dart:io'; // Penting: Untuk operasi file fisik 
import 'package:intl/intl.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:path_provider/path_provider.dart'; // Jangan lupa: flutter pub add path_provider

class LogHelper {
  static Future<void> writeLog(
    String message, {
    String source = "Unknown",
    int level = 2,
  }) async {
    // 1. Filter Konfigurasi (ENV) 
    final int configLevel = int.tryParse(dotenv.env['LOG_LEVEL'] ?? '2') ?? 2;
    final String muteList = dotenv.env['LOG_MUTE'] ?? '';

    if (level > configLevel) return;
    if (muteList.split(',').contains(source)) return;

    try {
      // 2. Format Waktu 
      DateTime now = DateTime.now();
      String timestamp = DateFormat('HH:mm:ss').format(now);
      String dateStamp = DateFormat('dd-MM-yyyy').format(now); // Untuk nama file log
      String label = _getLabel(level);
      String color = _getColor(level);

      // 3. Output ke VS Code Debug Console 
      dev.log(message, name: source, time: now, level: level * 100);

      // 4. Output ke Terminal (Print berwarna) 
      print('$color[$timestamp][$label][$source] -> $message\x1B[0m');

      // 5. TULIS KE FILE FISIK (Audit Logging HOTS) [cite: 34, 417]
      await _writeToFile(dateStamp, '[$timestamp][$label][$source] -> $message');

    } catch (e) {
      dev.log("Logging failed: $e", name: "SYSTEM", level: 1000);
    }
  }

  // Fungsi internal untuk menulis ke file secara asinkron [cite: 10, 417]
  static Future<void> _writeToFile(String fileName, String logEntry) async {
    try {
      // Mengambil lokasi folder dokumen aplikasi [cite: 34, 417]
      final directory = await getApplicationDocumentsDirectory();
      final path = '${directory.path}/logs';
      
      // Pastikan folder /logs sudah ada
      final folder = Directory(path);
      if (!await folder.exists()) {
        await folder.create(recursive: true);
      }

      // Tulis/Tambah pesan ke file fisik [cite: 34, 417]
      final file = File('$path/$fileName.log');
      await file.writeAsString('$logEntry\n', mode: FileMode.append);
    } catch (e) {
      dev.log("File write failed: $e", name: "LOG_SYSTEM");
    }
  }

  static String _getLabel(int level) {
    switch (level) {
      case 1: return "ERROR";
      case 2: return "INFO";
      case 3: return "VERBOSE";
      default: return "LOG";
    }
  }

  static String _getColor(int level) {
    switch (level) {
      case 1: return '\x1B[31m'; // Merah
      case 2: return '\x1B[32m'; // Hijau
      case 3: return '\x1B[34m'; // Biru
      default: return '\x1B[0m';
    }
  }
}