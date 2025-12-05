import 'package:flutter/material.dart';

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 240, 253, 244),
      appBar: AppBar(
        backgroundColor: const Color(0xFF059669),
        title: const Text("Help & Support"),
        titleTextStyle: TextStyle(
          color: Color.fromARGB(255, 255, 255, 255),
          fontSize: 20,
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // INTRO CARD
          Card(
            color: Colors.white,
            elevation: 3,
            shadowColor: Colors.black12,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    "How can we help you?",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "Explore FAQs, guides, and instructions on using the app.",
                    style: TextStyle(fontSize: 14, color: Colors.black54),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // EXPANDABLE SECTIONS
          _helpSection(
            title: "🌱 Crop Calendar",
            content:
                "The crop calendar helps you know the best months for sowing, growing, and harvesting each crop.",
          ),

          _helpSection(
            title: "🔍 Searching Crops",
            content:
                "Use the search bar to quickly find crops by name. You can also filter using categories like cereals, vegetables, fruits, etc.",
          ),

          _helpSection(
            title: "📅 View Sowing Calendar",
            content:
                "Tap the 'View Calendar' button on the crop calendar page to see sowing months clearly.",
          ),

          _helpSection(
            title: "📊 Sorting",
            content:
                "Use the A-Z sort button to list crops in alphabetical order (ascending/descending).",
          ),

          _helpSection(
            title: "📂 Filters",
            content:
                "Advanced filters let you refine crops by season, type, and suitability.",
          ),

          const SizedBox(height: 20),

          // CONTACT SUPPORT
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
                  Icon(
                    Icons.support_agent_rounded,
                    size: 40,
                    color: Colors.green,
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      "For additional support, contact us at:\n\nfarmassist.support@example.com",
                      style: TextStyle(fontSize: 14),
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

  // Helper widget for expandable help items
  static Widget _helpSection({required String title, required String content}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: ExpansionTile(
        iconColor: Colors.green,
        collapsedIconColor: Colors.green,
        title: Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              content,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
