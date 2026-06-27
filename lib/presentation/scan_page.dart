import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:logbook_app_001/features/logbook/log_controller.dart';
import 'package:image/image.dart' as img; 
import 'package:path_provider/path_provider.dart';

class ScanPage extends StatefulWidget {
  final LogController controller;
  final Map<String, dynamic> currentUser;

  const ScanPage({super.key, required this.controller, required this.currentUser});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  File? _imageFile;          
  File? _processedImageFile; 
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;
  String _statusHasil = "";

  Future<void> _ambilFotoBan() async {
    final XFile? foto = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 300,  // Resolusi kecil agar hitung piksel di RAM HP super ringan
      maxHeight: 300,
      imageQuality: 70,
    );

    if (foto != null) {
      setState(() {
        _imageFile = File(foto.path);
        _processedImageFile = null; 
        _statusHasil = ""; 
      });
    }
  }

  // ====== FUNGSI PCD: HITUNG PIKSEL ASLI ======
  Future<void> _prosesAnalisisBan() async {
    if (_imageFile == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final bytes = await _imageFile!.readAsBytes();
      final img.Image? originalImage = img.decodeImage(bytes);

      if (originalImage != null) {
        final img.Image grayscaleImage = img.grayscale(originalImage);
        final img.Image edgeDetectedImage = img.sobel(grayscaleImage);

        // Kodingan Matematika Piksel PCD Asli
        int totalPixels = edgeDetectedImage.width * edgeDetectedImage.height;
        int whitePixelCount = 0;

        for (int y = 0; y < edgeDetectedImage.height; y++) {
          for (int x = 0; x < edgeDetectedImage.width; x++) {
            final pixel = edgeDetectedImage.getPixel(x, y);
            if (pixel.r > 128) { 
              whitePixelCount++;
            }
          }
        }

        double kerapatanGaris = (whitePixelCount / totalPixels) * 100;

        String statusBan = "";
        if (kerapatanGaris > 12.0) {
          statusBan = "Ban Normal / Layak (${kerapatanGaris.toStringAsFixed(1)}%)";
        } else if (kerapatanGaris >= 5.0 && kerapatanGaris <= 12.0) {
          statusBan = "Ban Mulai Aus / Waspada (${kerapatanGaris.toStringAsFixed(1)}%)";
        } else {
          statusBan = "Ban Sangat Aus / Botak! (${kerapatanGaris.toStringAsFixed(1)}%)";
        }

        final tempDir = await getTemporaryDirectory();
        final processedFile = File('${tempDir.path}/pcd_result_${DateTime.now().millisecondsSinceEpoch}.png');
        await processedFile.writeAsBytes(img.encodePng(edgeDetectedImage));

        setState(() {
          _processedImageFile = processedFile;
          _isLoading = false;
          _statusHasil = statusBan; 
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal memproses PCD: $e"), backgroundColor: Colors.red),
      );
    }
  }

  void _simpanKeLogbook() async {
    if (_statusHasil.isEmpty || _processedImageFile == null) return;

    try {
      // REVISI: Menggunakan addLog dari controller bawaan UI depan
      await widget.controller.addLog(
        _statusHasil,
        _processedImageFile!.path,
        widget.currentUser['uid'] ?? "Kelompok 13",
        widget.currentUser['teamId'] ?? "MEKTRA_KLP_01", // ID Tim otomatis dinamis & cocok!
      );

      if (mounted) {
        Navigator.pop(context); 
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal menyimpan data: $e"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Inspeksi Kelayakan Ban"),
        backgroundColor: Colors.cyan,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _processedImageFile != null
                    ? Column(
                        children: [
                          const Text("Citra Hasil Deteksi Tepi (Sobel):", style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(_processedImageFile!, height: 320, width: 320, fit: BoxFit.cover),
                          ),
                        ],
                      )
                    : (_imageFile != null
                        ? Column(
                            children: [
                              const Text("Foto Ban Asli:", style: TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(_imageFile!, height: 320, width: 320, fit: BoxFit.cover),
                              ),
                            ],
                          )
                        : Container(
                            height: 320,
                            width: 320,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey[400]!),
                            ),
                            child: const Icon(Icons.camera_alt, size: 80, color: Colors.grey),
                          )),
                
                const SizedBox(height: 24),

                if (_statusHasil.isNotEmpty) ...[
                  Card(
                    color: Colors.cyan[50],
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      child: Column(
                        children: [
                          const Text("Hasil Analisis Tingkat Keausan:", style: TextStyle(fontSize: 14)),
                          const SizedBox(height: 4),
                          Text(
                            _statusHasil,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.cyan),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
                
                if (_isLoading)
                  const Column(
                    children: [
                      CircularProgressIndicator(color: Colors.cyan),
                      SizedBox(height: 12),
                      Text("Sedang memproses algoritma PCD Sobel..."),
                    ],
                  )
                else ...[
                  ElevatedButton.icon(
                    onPressed: _ambilFotoBan,
                    icon: const Icon(Icons.camera_alt),
                    label: const Text("Ambil Foto Tapak Ban"),
                    style: ElevatedButton.styleFrom(minimumSize: const Size(220, 50)),
                  ),
                  const SizedBox(height: 12),
                  if (_imageFile != null && _statusHasil.isEmpty)
                    ElevatedButton(
                      onPressed: _prosesAnalisisBan,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(220, 50),
                      ),
                      child: const Text("Jalankan Proses PCD"),
                    ),
                  if (_statusHasil.isNotEmpty)
                    ElevatedButton.icon(
                      onPressed: _simpanKeLogbook,
                      icon: const Icon(Icons.save),
                      label: const Text("Simpan Hasil PCD ke Log"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.cyan,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(220, 50),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}