import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hive_flutter/hive_flutter.dart'; 
import 'package:logbook_app_001/features/logbook/models/logbook_model.dart';
import 'package:logbook_app_001/features/onboarding/onboarding_view.dart';

void main() async {
  // 1. Wajib ada: Menjamin service Flutter siap sebelum aplikasi jalan
  WidgetsFlutterBinding.ensureInitialized();
  
  // 2. Load konfigurasi MongoDB URI dari file .env
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    debugPrint("File .env tidak ditemukan, pastikan sudah ada di root project.");
  }

  // 3. INISIALISASI HIVE (Kunci Fitur Offline-First)
  await Hive.initFlutter();
  
  // REVISI AMAN: Mengecek berdasarkan typeId asli dari LogbookModelAdapter
  final logbookAdapter = LogbookModelAdapter();
  if (!Hive.isAdapterRegistered(logbookAdapter.typeId)) {
    Hive.registerAdapter(logbookAdapter);
  }

  // Buka Box secara global: Box ini akan dipakai di LogController dan ScanPage
  await Hive.openBox<LogbookModel>('offline_logs');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TyreScan App', // Mengubah title agar sesuai tema baru
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.cyan,
          primary: Colors.cyan,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.cyan,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),
      // Aplikasi tetap mulai dari Onboarding / Alur Proyek Lama
      home: const OnboardingView(),
    );
  }
}