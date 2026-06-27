import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Tambahkan ini
import 'package:logbook_app_001/features/logbook/counter_controller.dart';

void main() {
  // Tambahkan baris ini di paling atas main
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Module 4 - Cloud Service Simulation Test', () {
    late CounterController controller;

    setUp(() {
      // WAJIB: Inisialisasi mock storage karena fungsi increment memanggil saveCounter
      SharedPreferences.setMockInitialValues({}); 
      controller = CounterController();
    });

    test('CS01 - Should return true when uploading existing history', () async {
      // (1) Arrange: Buat riwayat dulu
      // Pastikan pakai await karena sekarang fungsi ini async
      await controller.increment("admin"); 

      // (2) Act: Upload
      bool isUploaded = await controller.uploadLog();

      // (3) Assert
      expect(isUploaded, true);
    });

    test('CS02 - Should return false when history is empty', () async {
      // Act: Langsung upload tanpa aksi apapun
      bool isUploaded = await controller.uploadLog();

      // Assert
      expect(isUploaded, false);
    });
  });
}