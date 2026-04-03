import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

// Palette
const Color iosBg = Color(0xFFF2F2F7);
const Color iosGreen = Color(0xFF006D2C);
const Color iosDark = Color(0xFF1C1C1E);
const Color iosGrey = Color(0xFF8E8E93);

class NotificationPage extends StatefulWidget {
  final VoidCallback? onBack; // 🔥 callback

  const NotificationPage({super.key, this.onBack});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref().child(
    'notifications',
  );

  /// FUNGSI UNTUK MENAMPILKAN DETAIL
  void showNotifDetail(Map<String, dynamic> notif) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          notif['title'] ?? "Detail Notifikasi",
          style: const TextStyle(fontWeight: FontWeight.bold, color: iosDark),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Waktu: ${formatDate(notif['timestamp'])} ${formatTime(notif['timestamp'])}",
              style: const TextStyle(color: iosGrey, fontSize: 12),
            ),
            const SizedBox(height: 12),
            Text(
              notif['message'] ?? "-",
              style: const TextStyle(fontSize: 15, height: 1.5),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              // Jika belum dibaca, langsung tandai sudah dibaca di Firebase
              if (!(notif['isRead'] ?? false)) {
                await _dbRef.child(notif['key']).update({'isRead': true});
              }
              if (mounted) Navigator.pop(dialogContext);
            },
            child: const Text(
              "OK",
              style: TextStyle(color: iosGreen, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  /// MARK AS READ
  void markAsRead(String key) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "Tandai sudah dibaca?",
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        content: const Text("Notifikasi ini akan dianggap sudah Anda lihat."),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.of(dialogContext, rootNavigator: true).pop(),
            child: const Text("Batal", style: TextStyle(color: iosGrey)),
          ),
          TextButton(
            onPressed: () async {
              await _dbRef.child(key).update({'isRead': true});

              if (mounted) {
                Navigator.of(dialogContext, rootNavigator: true).pop();
              }
            },
            child: const Text("Ya", style: TextStyle(color: iosGreen)),
          ),
        ],
      ),
    );
  }

  String formatTime(int timestamp) {
    final time = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}";
  }

  String formatDate(int timestamp) {
    final time = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return "${time.day}/${time.month}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: iosBg,

      /// 🔥 BACK BUTTON FIX
      appBar: AppBar(
        backgroundColor: iosBg,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: iosGreen, size: 20),
          onPressed: () {
            if (widget.onBack != null) {
              // Jika dibuka lewat Tab (ada callback), pindah index ke Dashboard
              widget.onBack!();
            } else if (Navigator.canPop(context)) {
              // Jika dibuka lewat Navigator.push (manual), balik ke page sebelumnya
              Navigator.pop(context);
            }
          },
        ),
        title: const Text(
          "Notifications",
          style: TextStyle(color: iosDark, fontWeight: FontWeight.w700),
        ),
      ),

      /// DATA
      body: StreamBuilder<DatabaseEvent>(
        stream: _dbRef.orderByChild('timestamp').onValue,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: iosGreen),
            );
          }

          if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
            return const Center(
              child: Text("No Notifications", style: TextStyle(color: iosGrey)),
            );
          }

          final dataMap =
              snapshot.data!.snapshot.value as Map<dynamic, dynamic>;

          List<Map<String, dynamic>> notifications = [];

          dataMap.forEach((key, value) {
            notifications.add({
              'key': key,
              ...Map<String, dynamic>.from(value),
            });
          });

          notifications.sort(
            (a, b) => b['timestamp'].compareTo(a['timestamp']),
          );

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final notif = notifications[index];
              final isRead = notif['isRead'] ?? false;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: isRead
                      ? null
                      : const Border(
                          left: BorderSide(color: iosGreen, width: 4),
                        ),
                ),
                child: ListTile(
                  title: Text(
                    notif['title'] ?? '',
                    style: TextStyle(
                      fontWeight: isRead ? FontWeight.w600 : FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(notif['message'] ?? ''),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(formatTime(notif['timestamp'])),
                      if (!isRead)
                        const Icon(Icons.circle, size: 8, color: iosGreen),
                    ],
                  ),
                  onTap: () async {
                    if (!isRead) {
                      await _dbRef.child(notif['key']).update({'isRead': true});
                    }
                    showNotifDetail(notif);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
