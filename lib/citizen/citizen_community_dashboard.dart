import 'dart:async';
import 'package:flutter/material.dart';
import '../services/water_live_service.dart';

class CitizenCommunityDashboard extends StatefulWidget {
  const CitizenCommunityDashboard({super.key});

  @override
  State<CitizenCommunityDashboard> createState() =>
      _CitizenCommunityDashboardState();
}

class _CitizenCommunityDashboardState extends State<CitizenCommunityDashboard> {
  Timer? timer;

  double ph = 0;
  double turbidity = 0;
  double temperature = 0;

  String risk = "Loading...";
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchData();

    timer = Timer.periodic(const Duration(seconds: 30), (_) => fetchData());
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> fetchData() async {
    try {
      final data = await WaterLiveService.fetchLiveData();

      setState(() {
        ph = data["ph"] ?? 7.0;
        turbidity = data["turbidity"] ?? 1.0;
        temperature = data["temperature"] ?? 25.0;
        risk = _calculateRisk();
        loading = false;
      });
    } catch (e) {
      setState(() {
        risk = "Unable to fetch data";
        loading = false;
      });
    }
  }

  String _calculateRisk() {
    if (ph > 8.5 || turbidity > 3.0) {
      return "HIGH RISK";
    }
    if (turbidity > 1.5) {
      return "WARNING";
    }
    return "SAFE";
  }

  Color _riskColor() {
    if (risk == "HIGH RISK") return Colors.red;
    if (risk == "WARNING") return Colors.orange;
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _header(),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _riskBanner(),
                      const SizedBox(height: 20),
                      _liveCard("pH Level", ph, Colors.blue),
                      _liveCard("Turbidity", turbidity, Colors.purple),
                      _liveCard("Temperature (°C)", temperature, Colors.orange),
                      const SizedBox(height: 30),
                      _infoCard(),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _header() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0EA5E9), Color(0xFF14B8A6)],
        ),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              "Community Water Dashboard",
              style: TextStyle(fontSize: 22, color: Colors.white),
            ),
            SizedBox(height: 6),
            Text(
              "Live Water Quality Monitoring",
              style: TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }

  Widget _riskBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _riskColor().withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _riskColor(), width: 2),
      ),
      child: Row(
        children: [
          Icon(Icons.warning, color: _riskColor(), size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              risk,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: _riskColor(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _liveCard(String title, double value, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color,
          child: const Icon(Icons.water, color: Colors.white),
        ),
        title: Text(title),
        trailing: Text(
          value.toStringAsFixed(2),
          style: const TextStyle(fontSize: 18),
        ),
      ),
    );
  }

  Widget _infoCard() {
    return Card(
      color: Colors.blue.shade50,
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          "ℹ️ This dashboard updates automatically every 30 seconds using real-time AI-based water analysis.",
          style: TextStyle(fontSize: 14),
        ),
      ),
    );
  }
}
