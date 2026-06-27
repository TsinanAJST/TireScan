import 'dart:io';
import 'package:flutter/material.dart';
import 'package:logbook_app_001/features/logbook/log_controller.dart';
import 'package:logbook_app_001/features/logbook/models/logbook_model.dart';
import 'package:logbook_app_001/services/access_control_service.dart';
import 'package:logbook_app_001/features/logbook/log_editor_page.dart';
import 'package:logbook_app_001/features/auth/login_view.dart'; 
import 'package:logbook_app_001/presentation/scan_page.dart'; 

class LogView extends StatefulWidget {
  final Map<String, dynamic> currentUser;
  const LogView({super.key, required this.currentUser});

  @override
  State<LogView> createState() => _LogViewState();
}

class _LogViewState extends State<LogView> {
  final LogController _controller = LogController();

  @override
  void initState() {
    super.initState();
    _controller.loadLogs(widget.currentUser['teamId']);
  }

  void _goToEditor({LogbookModel? log, int? index}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LogEditorPage(
          log: log,
          index: index,
          controller: _controller,
          currentUser: widget.currentUser,
        ),
      ),
    );
  }

  void _handleLogout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginView()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("TyreScan Log: ${widget.currentUser['username']}"),
        backgroundColor: Colors.cyan,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: "Refresh Data",
            onPressed: () => _controller.loadLogs(widget.currentUser['teamId']),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Logout",
            onPressed: _handleLogout,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              onChanged: (value) => _controller.searchLog(value),
              decoration: InputDecoration(
                hintText: "Cari status ban...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                filled: true,
                fillColor: Colors.grey[100],
              ),
            ),
          ),
          
          Expanded(
            child: ValueListenableBuilder<List<LogbookModel>>(
              valueListenable: _controller.filteredLogs,
              builder: (context, logs, child) {
                if (logs.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.commute, size: 50, color: Colors.grey),
                        SizedBox(height: 10),
                        Text("Belum ada riwayat inspeksi ban."),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => _controller.loadLogs(widget.currentUser['teamId']),
                  color: Colors.cyan,
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 80),
                    itemCount: logs.length,
                    itemBuilder: (context, index) {
                      final log = logs[index];
                      final bool isOwner = log.authorId == widget.currentUser['uid'];

                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: ListTile(
                          // REVISI: Menampilkan preview foto asli dari kamera HP di sebelah kiri list
                          leading: log.imagePath.isNotEmpty && File(log.imagePath).existsSync()
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: Image.file(
                                    File(log.imagePath),
                                    width: 50,
                                    height: 50,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : Container(
                                  width: 50,
                                  height: 50,
                                  color: Colors.grey,
                                  child: Icon(Icons.image_not_supported, color: Colors.white),
                                ),
                          // REVISI: Mengubah log.title menjadi log.tyreStatus
                          title: Text(
                            "Status: ${log.tyreStatus}",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            "Waktu: ${log.date.length > 16 ? log.date.substring(0, 16).replaceAll('T', ' ') : log.date}",
                            style: TextStyle(color: Colors.grey[600], fontSize: 12),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Indikator sinkronisasi Cloud (Ikon awan kecil)
                              Icon(
                                log.id != null ? Icons.cloud_done : Icons.cloud_upload,
                                color: log.id != null ? Colors.green : Colors.orange,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              
                              if (AccessControlService.canPerform(
                                widget.currentUser['role'], 
                                AccessControlService.actionDelete, 
                                isOwner: isOwner
                              ))
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _controller.removeLog(index, widget.currentUser['role'], widget.currentUser['uid']),
                                ),
                            ],
                          ),
                          onTap: () => _goToEditor(log: log, index: index),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ScanPage(
                controller: _controller,       // <--- SEKARANG SUDAH JABAT TANGAN
                currentUser: widget.currentUser, // <--- DATA USER SUDAH SINKRON
              ),
            ),
          );
        },
        backgroundColor: Colors.cyan,
        child: const Icon(Icons.camera_alt, color: Colors.white), 
      ),
    );
  }
}