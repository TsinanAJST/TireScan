import 'dart:io'; // <--- Tambahkan baris ini di paling atas file
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:mongo_dart/mongo_dart.dart' hide Box; // Mencegah konflik nama Box antara Hive & Mongo
import 'package:logbook_app_001/services/mongo_service.dart';
import 'package:logbook_app_001/helpers/log_helper.dart';
import 'models/logbook_model.dart'; 
import 'package:logbook_app_001/services/access_control_service.dart';


class LogController {
  // Ambil referensi box Hive yang sudah dibuka di main.dart
  final Box<LogbookModel> _myBox = Hive.box<LogbookModel>('offline_logs');
  
  // Notifier untuk update UI secara reaktif
  final ValueNotifier<List<LogbookModel>> logsNotifier = ValueNotifier([]);
  final ValueNotifier<List<LogbookModel>> filteredLogs = ValueNotifier([]);

  Future<void> loadLogs(String teamId) async {
    // 1. Ambil data dari Hive (Lokal) terlebih dahulu agar UI langsung muncul
    final localData = _myBox.values.where((log) => log.teamId == teamId).toList();
    
    // Urutkan dari yang terbaru berdasarkan tanggal scan
    localData.sort((a, b) => b.date.compareTo(a.date));
    
    logsNotifier.value = localData; 
    filteredLogs.value = localData;

    try {
      // 2. Ambil data dari Cloud MongoDB Atlas
      final cloudData = await MongoService().getLogs(teamId);
      
      // REVISI AMAN: Jangan gunakan .clear() sembarangan agar data lokal tidak hilang.
      // Kita gabungkan data dari cloud ke dalam Hive jika belum ada.
      if (cloudData.isNotEmpty) {
        for (var cloudLog in cloudData) {
          // Cek apakah data cloud ini sudah ada di Hive berdasarkan tanggal/ID
          bool isExist = _myBox.values.any((localLog) => localLog.date == cloudLog.date);
          if (!isExist) {
            await _myBox.add(cloudLog);
          }
        }
      }

      // 3. Ambil data gabungan terbaru untuk di-render ke UI dashboard
      final updatedLocalData = _myBox.values.where((log) => log.teamId == teamId).toList();
      updatedLocalData.sort((a, b) => b.date.compareTo(a.date));

      logsNotifier.value = updatedLocalData;
      filteredLogs.value = updatedLocalData;
    } catch (e) {
      print("Error load dari cloud (menampilkan data offline): $e");
    }
  }

  // --- 2. ADD DATA (Simpan Lokal + Sync Cloud) ---
  Future<void> addLog(String tyreStatus, String imagePath, String authorId, String teamId) async {
    final newLog = LogbookModel(
      id: ObjectId().oid, // Generate ID sementara agar Hive punya key
      date: DateTime.now().toIso8601String(),
      tyreStatus: tyreStatus,
      imagePath: imagePath,
      authorId: authorId,
      teamId: teamId,
      isPublic: true,
    );

    // Langkah 1: Simpan ke Hive dulu (Biar user tidak nunggu loading)
    await _myBox.add(newLog);
    
    // Update UI lokal secara instan di posisi paling atas list
    logsNotifier.value = [newLog, ...logsNotifier.value];
    filteredLogs.value = logsNotifier.value;

    try {
      // Langkah 2: Coba kirim ke Cloud MongoDB
      await MongoService().insertLog(newLog);
      await LogHelper.writeLog("SUCCESS: Log TyreScan baru tersimpan di Atlas");
    } catch (e) {
      // Jika gagal internet, data tetap aman tersimpan di Hive lokal HP
      await LogHelper.writeLog("WARNING: Gagal upload ke Cloud, data TyreScan tersimpan offline", level: 1);
    }
  }

  // --- 3. UPDATE DATA ---
  Future<void> updateLog(int index, String newTyreStatus, String newImagePath) async {
    final currentLogs = List<LogbookModel>.from(logsNotifier.value);
    final oldLog = currentLogs[index];

    final updatedLog = LogbookModel(
      id: oldLog.id, 
      date: DateTime.now().toIso8601String(),
      tyreStatus: newTyreStatus,
      imagePath: newImagePath,
      authorId: oldLog.authorId,
      teamId: oldLog.teamId,
      isPublic: oldLog.isPublic,
    );

    try {
      await _myBox.putAt(index, updatedLog);

      currentLogs[index] = updatedLog;
      logsNotifier.value = currentLogs;
      filteredLogs.value = currentLogs;

      await MongoService().updateLog(updatedLog);
    } catch (e) {
      await LogHelper.writeLog("ERROR: Update Cloud gagal - $e", level: 1);
    }
  }

  // --- 4. REMOVE DATA (Gatekeeper + Sync + Delete Physical File) ---
  Future<void> removeLog(int index, String role, String userId) async {
    final target = logsNotifier.value[index];

    // Gatekeeper: Cek izin hapus (Role Ketua atau Pemilik)
    bool canDelete = AccessControlService.canPerform(
      role, 
      AccessControlService.actionDelete, 
      isOwner: target.authorId == userId
    );

    if (!canDelete) {
      await LogHelper.writeLog("SECURITY: Percobaan hapus ilegal oleh $userId", level: 1);
      return;
    }

    try {
      if (target.imagePath.isNotEmpty) {
        final fileGambar = File(target.imagePath);
        if (await fileGambar.exists()) {
          await fileGambar.delete(); // Menghapus file .png hasil PCD dari cache internal
          await LogHelper.writeLog("MEMORY: File gambar fisik berhasil dihapus dari storage HP", level: 3);
        }
      }

      // Hapus data dari Hive (Lokal)
      await _myBox.deleteAt(index);
      
      // Update UI dashboard secara instan
      final updatedList = List<LogbookModel>.from(logsNotifier.value);
      updatedList.removeAt(index);
      logsNotifier.value = updatedList;
      filteredLogs.value = updatedList;

      // Hapus data dari MongoDB (Cloud)
      if (target.id != null) {
        await MongoService().deleteLog(target.id!);
      }
      
      await LogHelper.writeLog("SUCCESS: Data TyreScan berhasil dihapus dari Lokal & Cloud");
    } catch (e) {
      await LogHelper.writeLog("ERROR: Gagal menghapus data TyreScan - $e", level: 1);
    }
  }

  // --- 5. SEARCH LOG ---
  void searchLog(String query) {
    if (query.isEmpty) {
      filteredLogs.value = logsNotifier.value;
    } else {
      filteredLogs.value = logsNotifier.value
          .where((log) => 
              log.tyreStatus.toLowerCase().contains(query.toLowerCase()) ||
              log.date.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
  }
}