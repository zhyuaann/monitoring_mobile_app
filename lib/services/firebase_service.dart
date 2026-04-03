import 'package:firebase_database/firebase_database.dart';

class FirebaseService {
  // Inisialisasi Firebase Realtime Database
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();

  // Fungsi untuk mendengarkan node 'realtime' secara terus-menerus (Stream)
  Stream<DatabaseEvent> getRealtimeSensorData() {
    return _dbRef.child('realtime').onValue;
  }
}
