import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 240, 253, 244),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 5, 150, 105),
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text("About App"),
        titleTextStyle: TextStyle(color: Color.fromARGB(255, 255, 255, 255)),
        centerTitle: true,
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // TOP CARD: APP LOGO + NAME
          Card(
            color: Colors.white,
            elevation: 4,
            shadowColor: Colors.black12,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: const [
                  Icon(
                    Icons.agriculture_rounded,
                    size: 70,
                    color: Color(0xFF059669),
                  ),
                  SizedBox(height: 16),
                  Text(
                    "Digital krishi",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    "Version 1.0.0",
                    style: TextStyle(fontSize: 14, color: Colors.black54),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // ABOUT DESCRIPTION
          Card(
            color: Colors.white,
            elevation: 3,
            shadowColor: Colors.black12,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: const Text(
                "Digital Krishi is a smart agricultural companion designed to help farmers "
                "with crop planning, sowing schedules, weather updates, market insights, "
                "and best farming practices.\n\n"
                "Our goal is to empower farmers with accurate and easy-to-understand "
                "information, supporting sustainable and profitable agriculture.",
                style: TextStyle(fontSize: 15, height: 1.45),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // FEATURES SECTION
          Card(
            color: Colors.white,
            elevation: 3,
            shadowColor: Colors.black12,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ExpansionTile(
              iconColor: Colors.green,
              collapsedIconColor: Colors.green,
              title: const Text(
                "⭐ Key Features",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text("• Crop Sowing Calendar"),
                      SizedBox(height: 6),
                      Text("• Weather Forecast & Alerts"),
                      SizedBox(height: 6),
                      Text("• Crop Category Filters"),
                      SizedBox(height: 6),
                      Text("• Digital Krishi Video Tutorials"),
                      SizedBox(height: 6),
                      Text("• Market Price Insights (coming soon)"),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // DEVELOPER CREDITS
          Card(
            color: Colors.white,
            elevation: 3,
            shadowColor: Colors.black12,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: const [
                  Icon(Icons.code_rounded, size: 40, color: Colors.green),
                  SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      "Developed with ❤️ by the Digital Krishi Team.\n"
                      "For feedback or suggestions:\n"
                      "support@digitalkrishi.in",
                      style: TextStyle(fontSize: 14, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
