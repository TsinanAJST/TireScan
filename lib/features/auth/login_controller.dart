class LoginController {
  // Task 2: Pakai Map untuk simpan banyak akun [cite: 147]
  final Map<String, String> _users = {
    "admin": "123",
    "tsinan": "2026",
  };

  bool login(String username, String password) {
    // Validasi login berdasarkan Map [cite: 117]
    if (_users.containsKey(username) && _users[username] == password) {
      return true;
    }
    return false;
  }
}