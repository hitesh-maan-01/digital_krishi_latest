// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'labour_model.dart';

class LabourMarketplace extends StatefulWidget {
  const LabourMarketplace({super.key});

  @override
  State<LabourMarketplace> createState() => _LabourMarketplaceState();
}

class _LabourMarketplaceState extends State<LabourMarketplace> {
  final Color brandGreen = const Color.fromARGB(255, 5, 150, 105);
  final Color textColorWhite = Colors.white;

  String selectedCategory = "All";
  String searchQuery = "";

  final List<Labourer> allWorkers = [
    Labourer(
      id: "1",
      name: "Arjun Singh",
      location: "Karnal, HR",
      workType: "Harvesting",
      dailyWage: 550,
      rating: 4.9,
      experience: "6 yrs",
      phone: "9876543210",
      isVerified: true,
      isContractor: true,
      groupSize: 12,
    ),
    Labourer(
      id: "2",
      name: "Ravi Kumar",
      location: "Sonipat, HR",
      workType: "Tractor",
      dailyWage: 850,
      rating: 4.7,
      experience: "10 yrs",
      phone: "9988776655",
      isVerified: true,
    ),
    Labourer(
      id: "3",
      name: "Sandeep Pal",
      location: "Meerut, UP",
      workType: "Sowing",
      dailyWage: 450,
      rating: 4.2,
      experience: "2 yrs",
      phone: "9122334455",
      status: WorkStatus.busy,
    ),
    Labourer(
      id: "4",
      name: "Prreetdeep Pal",
      location: "shamli, UP",
      workType: "Sowing",
      dailyWage: 450,
      rating: 4.2,
      experience: "2 yrs",
      phone: "9122334455",
      status: WorkStatus.busy,
    ),
    Labourer(
      id: "5",
      name: "Aryan Singh",
      location: "Karnal, HR",
      workType: "Harvesting",
      dailyWage: 550,
      rating: 4.9,
      experience: "6 yrs",
      phone: "9876543210",
      isVerified: true,
      isContractor: true,
      groupSize: 12,
    ),
    Labourer(
      id: "6",
      name: "Amandeepdeep Pal",
      location: "Pani, UP",
      workType: "Sowing",
      dailyWage: 450,
      rating: 4.2,
      experience: "2 yrs",
      phone: "9122334455",
      status: WorkStatus.busy,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final filteredList = allWorkers.where((w) {
      final matchesCat =
          selectedCategory == "All" || w.workType == selectedCategory;
      final matchesSearch = w.name.toLowerCase().contains(
        searchQuery.toLowerCase(),
      );
      return matchesCat && matchesSearch;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      appBar: AppBar(
        backgroundColor: brandGreen,
        title: Text(
          "Labour & Hiring Hub",
          style: TextStyle(color: textColorWhite, fontWeight: FontWeight.bold),
        ),
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildTopSearchSection(),
          _buildCategoryFilter(),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(15),
              itemCount: filteredList.length,
              itemBuilder: (context, index) =>
                  _buildProfessionalCard(filteredList[index]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopSearchSection() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 25),
      decoration: BoxDecoration(
        color: brandGreen,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: TextField(
        onChanged: (val) => setState(() => searchQuery = val),
        decoration: InputDecoration(
          hintText: "Search for workers or contractors...",
          prefixIcon: Icon(Icons.search, color: brandGreen),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryFilter() {
    List<String> cats = [
      "All",
      "Harvesting",
      "Sowing",
      "Tractor",
      "Irrigation",
    ];
    return SizedBox(
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: cats.length,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        itemBuilder: (context, i) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: ChoiceChip(
            label: Text(cats[i]),
            selected: selectedCategory == cats[i],
            onSelected: (val) => setState(() => selectedCategory = cats[i]),
            selectedColor: brandGreen,
            labelStyle: TextStyle(
              color: selectedCategory == cats[i] ? Colors.white : brandGreen,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfessionalCard(Labourer worker) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: brandGreen.withOpacity(0.1),
                    child: Icon(
                      worker.isContractor ? Icons.groups : Icons.person,
                      color: brandGreen,
                      size: 30,
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: CircleAvatar(
                      radius: 8,
                      backgroundColor: worker.statusColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          worker.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        if (worker.isVerified)
                          const Icon(
                            Icons.verified,
                            color: Colors.blue,
                            size: 16,
                          ),
                      ],
                    ),
                    Text(
                      worker.isContractor
                          ? "Contractor (Team: ${worker.groupSize})"
                          : "Individual Labourer",
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                    Text(
                      "📍 ${worker.location}",
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  Text(
                    "₹${worker.dailyWage.toInt()}",
                    style: TextStyle(
                      color: brandGreen,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const Text("per day", style: TextStyle(fontSize: 10)),
                ],
              ),
            ],
          ),
          const Divider(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _iconAction(Icons.history, "History"),
              _iconAction(Icons.star_border, "Rating"),
              ElevatedButton(
                onPressed: () => _showHiringOptions(worker),
                style: ElevatedButton.styleFrom(
                  backgroundColor: brandGreen,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  "HIRE / BOOK",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _iconAction(IconData icon, String label) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Colors.grey),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }

  void _showHiringOptions(Labourer worker) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Confirm Hiring: ${worker.name}",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: brandGreen,
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text("Select Work Dates"),
            ),
            ListTile(
              leading: const Icon(Icons.payments_outlined),
              title: const Text("Payment Method"),
              trailing: const Text("Cash / Digital"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Request sent to ${worker.name}!"),
                    backgroundColor: brandGreen,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: brandGreen,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text(
                "SEND HIRING REQUEST",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
