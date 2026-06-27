import 'package:hive/hive.dart';
import 'package:mongo_dart/mongo_dart.dart' show ObjectId;

// File ini wajib ada agar build_runner bisa bekerja
part 'logbook_model.g.dart'; 

@HiveType(typeId: 0) // Identitas class untuk Hive tetap sama (0)
class LogbookModel {
  @HiveField(0)
  final String? id; // Menyimpan ID dari MongoDB dalam bentuk String

  @HiveField(1)
  final String date; // Waktu inspeksi dilakukan

  @HiveField(2)
  final String tyreStatus; // Hasil analisis: "Normal", "Mulai Aus", "Sangat Aus"

  @HiveField(3)
  final String imagePath; // Menyimpan lokasi file foto ban di lokal HP

  @HiveField(4)
  final String authorId; // ID mahasiswa / penguji

  @HiveField(5)
  final String teamId; // ID kelompok (misal: TIM-13)

  @HiveField(6)
  final bool isPublic; // Status privasi (bawaan tugas HOTS)

  LogbookModel({
    this.id,
    required this.date,
    required this.tyreStatus,
    required this.imagePath,
    required this.authorId,
    required this.teamId,
    this.isPublic = true,
  });

  // Digunakan saat mengambil data dari MongoDB Atlas
  factory LogbookModel.fromMap(Map<String, dynamic> map) {
    return LogbookModel(
      id: (map['_id'] as ObjectId?)?.oid,
      date: map['date'] ?? '',
      tyreStatus: map['tyreStatus'] ?? 'Unknown',
      imagePath: map['imagePath'] ?? '',
      authorId: map['authorId'] ?? 'unknown_user',
      teamId: map['teamId'] ?? 'no_team',
      isPublic: map['isPublic'] ?? true,
    );
  }

  // Digunakan saat mengirim data ke MongoDB Atlas
  Map<String, dynamic> toMap() {
    return {
      '_id': id != null ? ObjectId.fromHexString(id!) : ObjectId(),
      'date': date,
      'tyreStatus': tyreStatus,
      'imagePath': imagePath,
      'authorId': authorId,
      'teamId': teamId,
      'isPublic': isPublic,
    };
  }
}