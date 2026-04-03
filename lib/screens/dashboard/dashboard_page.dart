import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:mobile_app/widgets/sensor_card.dart';
import 'package:mobile_app/services/firebase_service.dart';

const Color iosBg = Color(0xFFF2F2F7);
const Color iosGreen = Color(0xFF34C759);
const Color iosGrey = Color(0xFF8E8E93);

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final FirebaseService firebaseService = FirebaseService();

    return Scaffold(
      backgroundColor: iosBg,
      appBar: AppBar(
        backgroundColor: iosBg,
        elevation: 0,
        toolbarHeight: 140,
        centerTitle: false,
        leadingWidth: 250,
        leading: Padding(
          padding: const EdgeInsets.only(left: 20),
          child: Image.asset(
            'assets/images/logo2_e.png',
            height: 150,
            alignment: Alignment.centerLeft,
            fit: BoxFit.contain,
          ),
        ),
      ),
      body: StreamBuilder<DatabaseEvent>(
        stream: firebaseService.getRealtimeSensorData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: iosGreen),
            );
          }

          String phValue = "0.00";
          String ecValue = "0.00";
          String tempValue = "0.00";
          bool isAnomaly = false;

          if (snapshot.hasData && snapshot.data!.snapshot.value != null) {
            final data = snapshot.data!.snapshot.value as Map<dynamic, dynamic>;

            // Pastikan casting ke double aman
            double rawPh = (data['ph'] ?? 0.0).toDouble();
            double rawEc = (data['ec'] ?? 0.0).toDouble();
            double rawTemp = (data['temperature'] ?? 0.0).toDouble();

            // Rumus truncate 2 angka di belakang koma yang benar
            phValue = ((rawPh * 100).truncateToDouble() / 100).toStringAsFixed(
              2,
            );
            ecValue = ((rawEc * 100).truncateToDouble() / 100).toStringAsFixed(
              2,
            );
            tempValue = ((rawTemp * 100).truncateToDouble() / 100)
                .toStringAsFixed(2);

            isAnomaly = data['is_anomaly'] ?? false;
          }

          return CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              CupertinoSliverRefreshControl(
                onRefresh: () async {
                  await Future.delayed(const Duration(seconds: 1));
                },
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    if (isAnomaly) _buildAnomalyBanner(),
                    _buildFixedSensorCard("pH Level", phValue, "pH"),
                    const SizedBox(height: 16),
                    _buildFixedSensorCard(
                      "Electrical Conductivity",
                      ecValue,
                      "ppm | $tempValue°C",
                    ),
                    const SizedBox(height: 16),
                    _buildFixedSensorCard("Water Level", "28.70", "cm"),
                    const SizedBox(height: 100),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFixedSensorCard(String title, String value, String unit) {
    return SizedBox(
      height: 160,
      child: SensorCard(title: title, value: value, unit: unit),
    );
  }

  Widget _buildAnomalyBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(color: Colors.red.shade100, width: 1),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: Colors.red, size: 28),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Anomaly Detected",
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                Text(
                  "Pumps have been safety-locked.",
                  style: TextStyle(color: iosGrey, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
