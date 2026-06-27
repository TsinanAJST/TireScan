import 'package:flutter_dotenv/flutter_dotenv.dart';

class AccessControlService {
  // Mengambil daftar peran dari file .env (jika ada) atau default ke 'Anggota' [cite: 186]
  static List<String> get availableRoles =>
      dotenv.env['APP_ROLES']?.split(',') ?? ['Ketua', 'Anggota'];

  // Definisi aksi standar dalam aplikasi [cite: 186]
  static const String actionCreate = 'create';
  static const String actionRead = 'read';
  static const String actionUpdate = 'update';
  static const String actionDelete = 'delete';

  // Matrix perizinan: Menentukan hak akses dasar tiap peran [cite: 186]
  static final Map<String, List<String>> _rolePermissions = {
    'Ketua': [actionCreate, actionRead, actionUpdate, actionDelete], // Full CRUD [cite: 100]
    'Anggota': [actionCreate, actionRead], // Dasar hanya buat dan baca [cite: 100]
  };

  /// Fungsi utama Gatekeeper untuk validasi izin [cite: 179, 185]
  /// [isOwner] digunakan untuk mengecek apakah user adalah pemilik data tersebut (Owner-based RBAC) [cite: 186]
  static bool canPerform(String role, String action, {bool isOwner = false}) {
    final permissions = _rolePermissions[role] ?? [];
    bool hasBasicPermission = permissions.contains(action);

    // LOGIKA KHUSUS (Tugas HOTS): 
    // Anggota bisa Update/Delete HANYA jika dia adalah pemilik catatan (isOwner) [cite: 186, 314]
    if (role == 'Anggota' && (action == actionUpdate || action == actionDelete)) {
      return isOwner;
    }

    return hasBasicPermission;
  }
}