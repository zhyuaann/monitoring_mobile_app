import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/splash/splash_screen.dart';

void main() async {
  // Wajib ditambahkan karena kita melakukan inisialisasi (await) sebelum runApp
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Firebase menggunakan file opsi dari FlutterFire CLI
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const WongPonikApp());
}

class WongPonikApp extends StatelessWidget {
  const WongPonikApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'WongPonik',
      home: const SplashScreen(), // Menampilkan splash screen pertama kali
    );
  }
}
