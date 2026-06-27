import 'package:flutter_test/flutter_test.dart';
// Sesuaikan import ini dengan path asli di proyekmu
import 'package:logbook_app_001/features/auth/login_controller.dart';

void main() {
  group('Module 2 - LoginController Test', () {
    late LoginController authController;

    setUp(() {
      // (1) Arrange: Siapkan objek controller
      authController = LoginController();
    });

    test('HW01 - Should return true for valid admin credentials', () {
      // (2) Act: Jalankan fungsi login
      bool result = authController.login("admin", "123");

      // (3) Assert: Pastikan hasilnya true
      expect(result, true);
    });

    test('HW02 - Should return true for valid tsinan credentials', () {
      bool result = authController.login("tsinan", "2026");
      expect(result, true);
    });

    test('HW03 - Should return false for wrong password', () {
      bool result = authController.login("admin", "salah_pass");
      expect(result, false);
    });

    test('HW04 - Should return false for non-existent user', () {
      bool result = authController.login("unknown_user", "123");
      expect(result, false);
    });
  });
}