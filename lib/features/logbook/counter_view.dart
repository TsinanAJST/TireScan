import 'package:flutter/material.dart';
import 'package:logbook_app_001/features/logbook/counter_controller.dart';
import 'package:logbook_app_001/features/onboarding/onboarding_view.dart';

class CounterView extends StatefulWidget {
  final String username;
  const CounterView({super.key, required this.username});

  @override
  State<CounterView> createState() => _CounterViewState();
}

class _CounterViewState extends State<CounterView> {
  final CounterController _controller = CounterController();

  @override
  void initState() {
    super.initState();
    _initData();
  }

  void _initData() async {
    // Memuat data spesifik untuk user yang sedang login
    await _controller.loadLastValue(widget.username);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Logbook: ${widget.username}"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _showLogoutDialog(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 30),
            
            // --- TANTANGAN: WELCOME BANNER ---
            Container(
              padding: const EdgeInsets.all(15),
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.cyan.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.cyan.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.wb_sunny_outlined, color: Colors.orange),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "${_controller.getGreeting()}, ${widget.username}!",
                      style: const TextStyle(
                        fontSize: 18, 
                        fontWeight: FontWeight.bold, 
                        color: Colors.cyan
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),
            const Text("Total Hitungan Anda:"),
            Text(
              '${_controller.value}', 
              style: const TextStyle(
                fontSize: 80, 
                fontWeight: FontWeight.bold, 
                color: Colors.cyan
              ),
            ),
            const SizedBox(height: 20),
            
            // SLIDER 1-100 (Modul 1)
            Text("Step Tambah/Kurang: ${_controller.step}"),
            Slider(
              value: _controller.step.toDouble(),
              min: 1,
              max: 100,
              divisions: 99,
              activeColor: Colors.cyan,
              onChanged: (val) => setState(() => _controller.setStep(val.toInt())),
            ),
            
            const Divider(height: 40),
            const Text(
              "Riwayat Aktivitas (5 Terbaru):", 
              style: TextStyle(fontWeight: FontWeight.bold)
            ),
            const SizedBox(height: 10),
            ..._controller.history.map((log) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text(log, style: const TextStyle(color: Colors.grey)),
            )),
            const SizedBox(height: 100), // Ruang agar tidak tertutup tombol
          ],
        ),
      ),
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Tombol Kurang (Decrement)
          FloatingActionButton(
            heroTag: "dec",
            onPressed: () => setState(() => _controller.decrement(widget.username)),
            backgroundColor: Colors.orange,
            child: const Icon(Icons.remove),
          ),
          const SizedBox(width: 10),
          // Tombol Tambah (Increment)
          FloatingActionButton(
            heroTag: "inc",
            onPressed: () => setState(() => _controller.increment(widget.username)),
            backgroundColor: Colors.cyan,
            child: const Icon(Icons.add),
          ),
          const SizedBox(width: 10),
          // Tombol Reset
          FloatingActionButton(
            heroTag: "res",
            onPressed: () => setState(() => _controller.reset(widget.username)),
            backgroundColor: Colors.redAccent,
            child: const Icon(Icons.refresh),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Konfirmasi Logout"),
        content: const Text("Apakah Anda yakin ingin keluar?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: const Text("Batal")
          ),
          TextButton(
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const OnboardingView()),
                (route) => false,
              );
            },
            child: const Text("Ya, Keluar", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}