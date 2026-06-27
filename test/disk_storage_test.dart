import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:logbook_app_001/features/logbook/counter_controller.dart';

void main() {
  group('Module 3 - Save Data to Disk Test', () {
    late CounterController controller;
    const String testUser = "keita_test";

    setUp(() {
      // (1) Arrange: Mock storage agar kosong setiap mulai test
      SharedPreferences.setMockInitialValues({}); 
      controller = CounterController();
    });

    test('HW05 & HW06 - Should persist data across instances', () async {
      // (2) Act: Simpan nilai 10 menggunakan instance pertama
      controller.setStep(10);
      await controller.increment(testUser); // Nilai jadi 10 dan autosave 

      // Buat instance baru (seolah-olah aplikasi di-restart)
      final newController = CounterController();
      await newController.loadCounter(testUser);

      // (3) Assert: Cek apakah instance baru berhasil load angka 10
      expect(newController.value, 10, reason: "Data gagal dimuat dari disk");
    });

    test('HW07 - Should return 0 for new user with no data', () async {
      // Act: Load user yang belum pernah ada datanya
      await controller.loadCounter("user_baru");

      // Assert: Harus return 0 sesuai logika ?? 0 di kodinganmu 
      expect(controller.value, 0);
    });
  });
}