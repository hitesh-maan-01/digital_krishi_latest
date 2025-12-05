import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool notifications = true;
  bool darkMode = false;
  bool showHindi = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 240, 253, 244),
      appBar: AppBar(
        backgroundColor: const Color(0xFF059669),
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text("Settings"),
        titleTextStyle: TextStyle(color: Color.fromARGB(255, 255, 255, 255)),
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 🔧 GENERAL SETTINGS
          const Text(
            "General",
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),

          Card(
            color: Colors.white, // PURE WHITE
            elevation: 3,
            shadowColor: Colors.black12,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text("Enable Notifications"),
                  subtitle: const Text("Receive crop and weather alerts"),
                  activeColor: Colors.green,
                  value: notifications,
                  onChanged: (val) => setState(() => notifications = val),
                ),

                const Divider(height: 1),

                SwitchListTile(
                  title: const Text("Dark Mode"),
                  subtitle: const Text("Use dark theme at night"),
                  activeColor: Colors.green,
                  value: darkMode,
                  onChanged: (val) => setState(() => darkMode = val),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 🌐 LANGUAGE SETTINGS
          const Text(
            "Language",
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),

          Card(
            color: Colors.white, // PURE WHITE
            elevation: 3,
            shadowColor: Colors.black12,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text("Show Hindi Names"),
                  subtitle: const Text("Display crop names in Hindi"),
                  activeColor: Colors.green,
                  value: showHindi,
                  onChanged: (val) => setState(() => showHindi = val),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 💬 SUPPORT SECTION
          const Text(
            "Support",
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),

          Card(
            color: Colors.white, // PURE WHITE
            elevation: 3,
            shadowColor: Colors.black12,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.policy_rounded,
                    color: Colors.green,
                  ),
                  title: const Text("Privacy Policy"),
                  onTap: () {},
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.description_rounded,
                    color: Colors.green,
                  ),
                  title: const Text("Terms & Conditions"),
                  onTap: () {},
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.contact_support_rounded,
                    color: Colors.green,
                  ),
                  title: const Text("Contact Support"),
                  onTap: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
