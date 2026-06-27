import 'package:flutter/material.dart';
import 'package:logbook_app_001/features/auth/login_view.dart';

class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // --- SARAN TITLE & DESC UNTUK LAPORAN ---
  final List<Map<String, String>> onboardingData = [
    {
      "title": "Digital Logbook",
      "desc": "Solusi praktis pencatatan aktivitas harian mahasiswa secara digital dan terstruktur.",
      "image": "assets/images/onboarding1.jpeg" // Diubah ke .jpeg
    },
    {
      "title": "Data Persistence",
      "desc": "Implementasi sistem penyimpanan lokal yang memastikan data Anda tetap aman dan sinkron.",
      "image": "assets/images/onboarding2.jpeg" // Diubah ke .jpeg
    },
    {
      "title": "User-Specific Access",
      "desc": "Kelola riwayat aktivitas secara personal dengan sistem keamanan login yang terintegrasi.",
      "image": "assets/images/onboarding3.jpeg" // Diubah ke .jpeg
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (value) => setState(() => _currentPage = value),
                itemCount: onboardingData.length,
                itemBuilder: (context, index) => Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      onboardingData[index]["image"]!,
                      height: 250,
                      errorBuilder: (context, error, stackTrace) => 
                        const Icon(Icons.image_not_supported, size: 100, color: Colors.cyan),
                    ),
                    const SizedBox(height: 40),
                    Text(
                      onboardingData[index]["title"]!,
                      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.cyan),
                    ),
                    const SizedBox(height: 15),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Text(
                        onboardingData[index]["desc"]!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // --- PAGE INDICATOR ---
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                onboardingData.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.only(right: 8),
                  height: 10,
                  width: _currentPage == index ? 25 : 10,
                  decoration: BoxDecoration(
                    color: _currentPage == index ? Colors.cyan : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 40),
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
              child: ElevatedButton(
                onPressed: () {
                  if (_currentPage == onboardingData.length - 1) {
                    Navigator.pushReplacement(
                      context, 
                      MaterialPageRoute(builder: (context) => const LoginView())
                    );
                  } else {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 300), 
                      curve: Curves.easeInOut
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyan,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  _currentPage == onboardingData.length - 1 ? "Masuk ke Aplikasi" : "Lanjut",
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}