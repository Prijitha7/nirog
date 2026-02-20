import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class AdminAlertsScreen extends StatefulWidget {
  const AdminAlertsScreen({super.key});

  @override
  State<AdminAlertsScreen> createState() => _AdminAlertsScreenState();
}

class _AdminAlertsScreenState extends State<AdminAlertsScreen> {
  String status = "active";
  static const Color alertPrimary = Color(0xFFEF4444);

  // ================= STATIC ALERT DATA =================

  final Map<String, List<Map<String, dynamic>>> alerts = {
    "active": [
      {
        "village": "Dispur",
        "message": "High risk detected - 12 diarrhea cases",
        "ai": "AI: 75%",
        "time": "2 hours ago",
        "color": Colors.red,
        "icon": LucideIcons.alertTriangle,
      },
      {
        "village": "Guwahati",
        "message": "Water contamination + health cases spike",
        "ai": "AI: 85%",
        "time": "3 hours ago",
        "color": Colors.red,
        "icon": LucideIcons.alertTriangle,
      },
    ],
    "sent": [
      {
        "village": "Hengrabari",
        "message": "Medical camp scheduled",
        "badge": "Sent to: District Health Officer",
        "time": "1 day ago",
        "color": Colors.blue,
        "icon": LucideIcons.send,
      },
    ],
    "resolved": [
      {
        "village": "Uzan Bazar",
        "message": "Water testing completed - All clear",
        "badge": "Resolved by: Dr. Sharma",
        "time": "3 days ago",
        "color": Colors.green,
        "icon": LucideIcons.checkCircle,
      },
    ],
  };

  @override
  Widget build(BuildContext context) {
    final currentAlerts = alerts[status]!;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          "Alerts & Actions",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: alertPrimary,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          _tabs(),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: currentAlerts.length,
              itemBuilder: (context, i) {
                final a = currentAlerts[i];

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border(
                      left: BorderSide(color: a["color"], width: 4),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: a["color"].withOpacity(0.1),
                            child: Icon(a["icon"], color: a["color"]),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              a["village"],
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          if (a["ai"] != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                a["ai"],
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.red,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(a["message"]),
                      if (a["badge"] != null) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: a["color"].withOpacity(0.08),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            a["badge"],
                            style: TextStyle(fontSize: 12, color: a["color"]),
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Text(
                        a["time"],
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      if (status == "active") ...[
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: alertPrimary,
                            minimumSize: const Size(double.infinity, 42),
                          ),
                          onPressed: () {},
                          icon: const Icon(LucideIcons.send, size: 16),
                          label: const Text("Send Alert"),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ================= TABS =================

  Widget _tabs() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          "active",
          "sent",
          "resolved",
        ].map((val) => _tabButton(val)).toList(),
      ),
    );
  }

  Widget _tabButton(String value) {
    bool isSelected = status == value;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => status = value),
        child: Column(
          children: [
            Text(
              value.toUpperCase(),
              style: TextStyle(
                color: isSelected ? alertPrimary : Colors.grey,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            if (isSelected)
              Container(
                height: 2,
                width: 40,
                color: alertPrimary,
                margin: const EdgeInsets.only(top: 4),
              ),
          ],
        ),
      ),
    );
  }
}
