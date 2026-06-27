import 'dart:io';
import 'package:flutter/material.dart';
import 'package:logbook_app_001/features/logbook/log_controller.dart';
import 'package:logbook_app_001/features/logbook/models/logbook_model.dart';

class LogEditorPage extends StatefulWidget {
  final LogbookModel? log;
  final int? index;
  final LogController controller;
  final Map<String, dynamic> currentUser;

  const LogEditorPage({
    super.key, 
    this.log, 
    this.index, 
    required this.controller, 
    required this.currentUser
  });

  @override
  State<LogEditorPage> createState() => _LogEditorPageState();
}

class _LogEditorPageState extends State<LogEditorPage> {
  // Catatan: Kita hapus TextEditingController lama karena sudah tidak mengetik teks lagi

  @override
  Widget build(BuildContext context) {
    // Pastikan ada data log yang dilempar, jika null tampilkan pesan kosong
    final log = widget.log;
    if (log == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Detail Inspeksi"), backgroundColor: Colors.cyan),
        body: const Center(child: Text("Data tidak ditemukan.")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Detail Hasil Inspeksi"),
        backgroundColor: Colors.cyan,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Tampilan Foto Ban yang Diinspeksi
            Center(
              child: log.imagePath.isNotEmpty && File(log.imagePath).existsSync()
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        File(log.imagePath),
                        height: 300,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    )
                  : Container(
                      height: 250,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.image_not_supported, size: 60, color: Colors.grey),
                    ),
            ),
            
            const SizedBox(height: 24),
            
            // 2. Card Detail Informasi Ban
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "HASIL ANALISIS PCD & ML",
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.analytics, color: Colors.cyan),
                        const SizedBox(width: 10),
                        Text(
                          log.tyreStatus,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.cyan),
                        ),
                      ],
                    ),
                    
                    const Divider(height: 24),
                    
                    const Text(
                      "WAKTU PEMERIKSAAN",
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.calendar_month, color: Colors.grey),
                        const SizedBox(width: 10),
                        Text(
                          log.date.length > 16 ? log.date.substring(0, 16).replaceAll('T', ' ') : log.date,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ],
                    ),

                    const Divider(height: 24),
                    
                    const Text(
                      "PENGUJI (AUTHOR ID)",
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.person, color: Colors.grey),
                        const SizedBox(width: 10),
                        Text(
                          log.authorId,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 30),
            
            // 3. Tombol Kembali
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyan,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text("Kembali ke Riwayat", style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}