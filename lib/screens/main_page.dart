import 'package:flutter/material.dart';
import 'package:mobile_app/screens/dashboard/dashboard_page.dart';
import 'package:mobile_app/screens/history/history_page.dart';
import 'package:mobile_app/screens/notification/notification_page.dart';

// Palette Apple (Konsisten)
const Color iosBg = Color(0xFFF2F2F7);
const Color iosGreen = Color(0xFF006D2C);
const Color iosDark = Color(0xFF1C1C1E);
const Color iosGrey = Color(0xFF8E8E93);

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _currentIndex = 0;

  // PERBAIKAN: Langsung inisialisasi di sini untuk menghindari LateInitializationError
  final PageController _pageController = PageController(initialPage: 0);

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    // Pindahkan halaman dengan animasi halus
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // List halaman didefinisikan di sini
    final List<Widget> _pages = [
      const DashboardPage(),
      NotificationPage(onBack: () => _onTabTapped(0)),
      HistoryPage(onBack: () => _onTabTapped(0)),
    ];

    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: _onPageChanged,
        physics: const BouncingScrollPhysics(), // Efek pantul khas iOS
        children: _pages,
      ),
      bottomNavigationBar: Container(
        // 🔥 GUNAKAN PADDING UNTUK TINGGI YANG PAS
        padding: const EdgeInsets.only(bottom: 25, top: 12),
        decoration: BoxDecoration(
          // 🔥 GANTI KE WARNA PUTIH YANG LEBIH LEMBUT ATAU SAMA DENGAN BG
          color: iosBg.withOpacity(0.94),
          border: Border(
            top: BorderSide(color: Colors.grey.withOpacity(0.3), width: 0.5),
          ),
        ),
        child: Theme(
          data: ThemeData(
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
          ),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: _onTabTapped,
            showSelectedLabels: false,
            showUnselectedLabels: false,
            type: BottomNavigationBarType.fixed,

            // 🔥 BUAT BACKGROUND TRANSPARAN AGAR MENGIKUTI CONTAINER
            backgroundColor: Colors.transparent,
            elevation: 0,

            selectedItemColor: iosGreen,
            unselectedItemColor: iosGrey.withOpacity(0.6),

            selectedFontSize: 0,
            unselectedFontSize: 0,
            iconSize: 35,

            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_rounded),
                label: '',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.notifications_rounded),
                label: '',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.history_rounded),
                label: '',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
