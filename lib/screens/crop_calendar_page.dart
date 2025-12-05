// ignore_for_file: depend_on_referenced_packages, unnecessary_underscores, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class SowingCalendarPage extends StatefulWidget {
  const SowingCalendarPage({super.key});

  @override
  State<SowingCalendarPage> createState() => _SowingCalendarPageState();
}

class _SowingCalendarPageState extends State<SowingCalendarPage> {
  bool isLoading = true;
  bool isAscending = true;
  List<Map<String, dynamic>> allCrops = [];
  List<Map<String, dynamic>> filteredCrops = [];

  // --- Search & Filter state ---
  String searchQuery = "";
  String selectedCategory = "All"; // All, Vegetables, Cereals, Fruits
  String selectedMonth = "All"; // All or Jan..Dec
  bool winterOnly = false;

  final List<String> categoryList = ["All", "Vegetables", "Cereals", "Fruits"];
  final List<String> months = [
    "All",
    "Jan",
    "Feb",
    "Mar",
    "Apr",
    "May",
    "Jun",
    "Jul",
    "Aug",
    "Sep",
    "Oct",
    "Nov",
    "Dec",
  ];

  @override
  void initState() {
    super.initState();
    // simulate loading
    Future.delayed(const Duration(seconds: 1), () {
      _loadCrops();
    });
  }

  void _loadCrops() {
    allCrops = [
      {
        "id": "rice",
        "name": "Rice",
        "season": "June–July (Kharif), October–November (Rabi)",
        "imagePath": "assets/crops/rice.png",
        "monthList": [6, 7, 10, 11],
        "description":
            "Rice is the most consumed cereal after wheat, providing over half the daily calories for much of the world...",
        "category": "Cereals",
        "soil": "Clayey to loamy, water-retentive",
        "climate": "Warm, flooded-paddy conditions",
        "irrigation": "Continuous standing water during vegetative stage",
        "spacing": "20–25 cm",
        "tips": "Use recommended varieties and maintain proper water level.",
      },
      {
        "id": "tomato",
        "name": "Tomato",
        "season": "September–December",
        "imagePath": "assets/crops/tomato.png",
        "monthList": [9, 10, 11, 12],
        "description": "Tomato is a popular warm-season vegetable...",
        "category": "Vegetables",
        "soil": "Well-drained loam",
        "climate": "Warm, frost-free",
        "irrigation": "Regular moderate irrigation",
        "spacing": "45–60 cm",
        "tips": "Stake plants and remove suckers for better yield.",
      },
      {
        "id": "okra",
        "name": "Okra",
        "season": "February–March, June–July, October–November",
        "imagePath": "assets/crops/okra.png",
        "monthList": [2, 3, 6, 7, 10, 11],
        "description": "Okra thrives in warm climates...",
        "category": "Vegetables",
        "soil": "Sandy loam",
        "climate": "Warm",
        "irrigation": "Moderate",
        "spacing": "30–45 cm",
        "tips": "Succession sowing increases harvest window.",
      },
      {
        "id": "pumpkin",
        "name": "Pumpkin",
        "season": "January–March, May–June, September–December",
        "imagePath": "assets/crops/pumpkin.png",
        "monthList": [1, 2, 3, 5, 6, 9, 10, 11, 12],
        "description": "Pumpkin is widely grown...",
        "category": "Vegetables",
        "soil": "Sandy loam",
        "climate": "Warm",
        "irrigation": "Regular",
        "spacing": "90–120 cm",
        "tips": "Use pollinator-friendly practices.",
      },
      {
        "id": "cabbage",
        "name": "Cabbage",
        "season": "October–February",
        "imagePath": "assets/crops/cabbage.png",
        "monthList": [10, 11, 12, 1, 2],
        "description": "Cabbage is a cool-season crop...",
        "category": "Vegetables",
        "soil": "Fertile loam",
        "climate": "Cool",
        "irrigation": "Moderate",
        "spacing": "30–45 cm",
        "tips": "Ensure even moisture for head formation.",
      },
      {
        "id": "carrot",
        "name": "Carrot",
        "season": "October–February",
        "imagePath": "assets/crops/carrot.png",
        "monthList": [10, 11, 12, 1, 2],
        "description":
            "Carrot is cultivated mainly in high altitude regions...",
        "category": "Vegetables",
        "soil": "Sandy loam",
        "climate": "Cool",
        "irrigation": "Moderate",
        "spacing": "5–10 cm",
        "tips": "Thinning improves root shape.",
      },
      {
        "id": "beetroot",
        "name": "Beetroot",
        "season": "October–February",
        "imagePath": "assets/crops/beetroot.png",
        "monthList": [10, 11, 12, 1, 2],
        "description": "Beetroot is grown in cool regions...",
        "category": "Vegetables",
        "soil": "Loamy",
        "climate": "Cool",
        "irrigation": "Moderate",
        "spacing": "10–15 cm",
        "tips": "Maintain uniform moisture.",
      },
      {
        "id": "spinach",
        "name": "Spinach",
        "season": "All time except rainy season",
        "imagePath": "assets/crops/spinach.png",
        "monthList": [1, 2, 3, 4, 5, 6, 9, 10, 11, 12],
        "description": "Spinach is a leafy vegetable...",
        "category": "Vegetables",
        "soil": "Fertile loam",
        "climate": "Cool to warm",
        "irrigation": "Regular",
        "spacing": "10–15 cm",
        "tips": "Partial shade helps in hot months.",
      },
      {
        "id": "onion",
        "name": "Onion",
        "season": "December–March",
        "imagePath": "assets/crops/onion.png",
        "monthList": [12, 1, 2, 3],
        "description": "Onion is an important vegetable crop...",
        "category": "Vegetables",
        "soil": "Loam",
        "climate": "Cool",
        "irrigation": "Moderate",
        "spacing": "10–15 cm",
        "tips": "Use well-decomposed manure.",
      },
      {
        "id": "beans",
        "name": "Beans",
        "season": "All time except rainy days",
        "imagePath": "assets/crops/beans.png",
        "monthList": [1, 2, 3, 4, 5, 6, 9, 10, 11, 12],
        "description": "Beans are grown year-round...",
        "category": "Vegetables",
        "soil": "Fertile loam",
        "climate": "Warm",
        "irrigation": "Moderate",
        "spacing": "20–30 cm",
        "tips": "Support climbers with trellis.",
      },
      {
        "id": "snake_gourd",
        "name": "Snake Gourd",
        "season": "January–March, September–December",
        "imagePath": "assets/crops/snake_gourd.png",
        "monthList": [1, 2, 3, 9, 10, 11, 12],
        "description": "Snake gourd is a climbing vegetable...",
        "category": "Vegetables",
        "soil": "Fertile loam",
        "climate": "Warm",
        "irrigation": "Regular",
        "spacing": "60–90 cm",
        "tips": "Provide support for vines.",
      },
      {
        "id": "maize",
        "name": "Maize",
        "season": "February–March, June–July",
        "imagePath": "assets/crops/maize.png",
        "monthList": [2, 3, 6, 7],
        "description": "Maize is a warm-season cereal...",
        "category": "Cereals",
        "soil": "Loam to sandy loam",
        "climate": "Warm",
        "irrigation": "Moderate",
        "spacing": "20–30 cm",
        "tips": "Monitor for stem borers.",
      },
      {
        "id": "brinjal",
        "name": "Brinjal",
        "season": "September–December",
        "imagePath": "assets/crops/brinjal.png",
        "monthList": [9, 10, 11, 12],
        "description": "Brinjal (eggplant) thrives in warm climates...",
        "category": "Vegetables",
        "soil": "Well-drained fertile soil",
        "climate": "Warm",
        "irrigation": "Regular",
        "spacing": "60–90 cm",
        "tips": "Use resistant varieties.",
      },
      {
        "id": "cucumber",
        "name": "Cucumber",
        "season": "January–March, September–December",
        "imagePath": "assets/crops/cucumber.png",
        "monthList": [1, 2, 3, 9, 10, 11, 12],
        "description": "Cucumber grows well in cooler seasons...",
        "category": "Vegetables",
        "soil": "Sandy loam",
        "climate": "Cool to warm",
        "irrigation": "Regular",
        "spacing": "60–90 cm",
        "tips": "Provide trellis for vines.",
      },
      {
        "id": "radish",
        "name": "Radish",
        "season": "October–February",
        "imagePath": "assets/crops/radish.png",
        "monthList": [10, 11, 12, 1, 2],
        "description": "Radish prefers cool and moist climates...",
        "category": "Vegetables",
        "soil": "Sandy loam",
        "climate": "Cool",
        "irrigation": "Regular",
        "spacing": "5–10 cm",
        "tips": "Maintain soil moisture.",
      },
      {
        "id": "green_chilli",
        "name": "Green Chilli",
        "season": "May–June, August–September",
        "imagePath": "assets/crops/green_chilli.png",
        "monthList": [5, 6, 8, 9],
        "description": "Green chilli is a warm weather crop...",
        "category": "Vegetables",
        "soil": "Well-drained fertile soil",
        "climate": "Warm",
        "irrigation": "Moderate",
        "spacing": "30–45 cm",
        "tips": "Protect from heavy winds.",
      },
    ];

    // initial filtered list
    filteredCrops = List.from(allCrops);

    setState(() {
      isLoading = false;
    });
  }

  void sortCrops() {
    filteredCrops.sort(
      (a, b) => isAscending
          ? a['name'].compareTo(b['name'])
          : b['name'].compareTo(a['name']),
    );
    setState(() {});
  }

  void _applyFilters() {
    final query = searchQuery.trim().toLowerCase();

    filteredCrops = allCrops.where((crop) {
      final name = (crop['name'] as String).toLowerCase();
      final category = (crop['category'] as String).toLowerCase();

      final matchesSearch = query.isEmpty ? true : name.contains(query);
      final matchesCategory = selectedCategory == 'All'
          ? true
          : category == selectedCategory.toLowerCase();

      final matchesMonth = selectedMonth == 'All'
          ? true
          : (() {
              final index = months.indexOf(selectedMonth);
              if (index <= 0) return true;
              return (crop['monthList'] as List).contains(index);
            })();

      final matchesWinter = !winterOnly
          ? true
          : (crop['monthList'] as List).any(
              (m) => [10, 11, 12, 1, 2].contains(m),
            );

      return matchesSearch && matchesCategory && matchesMonth && matchesWinter;
    }).toList();

    setState(() {});
  }

  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "Advanced Filters",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  // winter only switch
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Only Winter Crops"),
                      Switch(
                        value: winterOnly,
                        onChanged: (v) {
                          setModalState(() => winterOnly = v);
                          setState(() => _applyFilters());
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // month selector
                  Wrap(
                    spacing: 8,
                    children: months.map((m) {
                      final isSel = selectedMonth == m;
                      return ChoiceChip(
                        label: Text(m),
                        selected: isSel,
                        onSelected: (_) {
                          setModalState(() => selectedMonth = m);
                          setState(() => _applyFilters());
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () {
                          setState(() {
                            winterOnly = false;
                            selectedMonth = 'All';
                            _applyFilters();
                          });
                          Navigator.pop(context);
                        },
                        child: const Text('Reset'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(
                            255,
                            5,
                            150,
                            105,
                          ),
                        ),
                        child: const Text('Done'),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void showCalendarDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Enhanced Sowing Calendar'),
        content: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: [
              const DataColumn(label: Text('Crop')),
              for (var m = 1; m <= 12; m++)
                DataColumn(label: Text(_monthShort(m))),
            ],
            rows: allCrops.map((crop) {
              return DataRow(
                cells: [
                  DataCell(
                    Row(
                      children: [
                        Image.asset(crop["imagePath"], width: 32, height: 32),
                        const SizedBox(width: 8),
                        Text(crop["name"]),
                      ],
                    ),
                  ),
                  for (var m = 1; m <= 12; m++)
                    DataCell(
                      (crop['monthList'] as List).contains(m)
                          ? const Icon(
                              Icons.event_available,
                              color: Colors.green,
                            )
                          : const SizedBox.shrink(),
                    ),
                ],
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              selectionColor: Color.fromARGB(255, 5, 150, 105),
            ),
          ),
        ],
      ),
    );
  }

  void showCropDetail(Map<String, dynamic> crop) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Row(
          children: [
            Image.asset(crop['imagePath'], width: 40, height: 40),
            const SizedBox(width: 8),
            Text(crop['name']),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Sowing Season: ${crop['season']}"),
              const SizedBox(height: 12),
              Text(crop['description']),
              const SizedBox(height: 12),
              Text('Category: ${crop['category']}'),
              const SizedBox(height: 8),
              Text('Soil: ${crop['soil']}'),
              const SizedBox(height: 8),
              Text('Irrigation: ${crop['irrigation']}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(color: Color.fromARGB(255, 5, 150, 105)),
            ),
          ),
        ],
      ),
    );
  }

  static String _monthShort(int m) => const [
    "",
    "Jan",
    "Feb",
    "Mar",
    "Apr",
    "May",
    "Jun",
    "Jul",
    "Aug",
    "Sep",
    "Oct",
    "Nov",
    "Dec",
  ][m];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 240, 253, 244),
      appBar: AppBar(
        title: const Text("Sowing Calendar"),
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20),
        backgroundColor: const Color(0xFF059669),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // ---------------- TOP BAR ----------------
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: showCalendarDialog,
                  icon: const Icon(Icons.calendar_today),
                  label: const Text("View Calendar"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF059669),
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(
                    isAscending
                        ? Icons.sort_by_alpha
                        : Icons.sort_by_alpha_outlined,
                  ),
                  onPressed: () {
                    setState(() {
                      isAscending = !isAscending;
                      sortCrops();
                    });
                  },
                  tooltip: isAscending ? "Sort Ascending" : "Sort Descending",
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ---------------- SEARCH BAR ----------------
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: TextField(
                onChanged: (value) {
                  setState(() {
                    searchQuery = value;
                    _applyFilters();
                  });
                },
                decoration: InputDecoration(
                  hintText: "Search crops...",
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            setState(() {
                              searchQuery = "";
                              _applyFilters();
                            });
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // ---------------- CATEGORY CHIPS ----------------
            SizedBox(
              height: 45,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: categoryList.map((cat) {
                  final isSelected = selectedCategory == cat;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: isSelected,
                      selectedColor: const Color(0xFF059669),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                      ),
                      onSelected: (_) {
                        setState(() {
                          selectedCategory = cat;
                          _applyFilters();
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 10),

            // ---------------- FILTER BUTTON ----------------
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: _openFilterSheet,
                icon: const Icon(Icons.filter_list, color: Colors.white),
                label: const Text(
                  "Filters",
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF059669),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ---------------- LIST / SHIMMER ----------------
            Expanded(
              child: isLoading
                  ? _buildShimmer()
                  : filteredCrops.isEmpty
                  ? const Center(child: Text("No crops available"))
                  : ListView.builder(
                      itemCount: filteredCrops.length,
                      itemBuilder: (context, index) {
                        final crop = filteredCrops[index];

                        return TweenAnimationBuilder(
                          tween: Tween<double>(begin: 0, end: 1),
                          duration: Duration(milliseconds: 450 + index * 50),
                          curve: Curves.easeOut,
                          builder: (context, value, child) {
                            return Transform.translate(
                              offset: Offset(0, (1 - value) * 20),
                              child: Opacity(opacity: value, child: child),
                            );
                          },

                          child: GestureDetector(
                            onTap: () => showCropDetail(crop),
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),

                                // Gradient Card
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.white,
                                    Colors.grey.shade100,
                                    Colors.white,
                                  ],
                                ),

                                // Soft Shadows
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.08),
                                    offset: const Offset(0, 4),
                                    blurRadius: 12,
                                  ),
                                  BoxShadow(
                                    color: Colors.white.withOpacity(0.8),
                                    offset: const Offset(-4, -4),
                                    blurRadius: 12,
                                  ),
                                ],
                              ),

                              child: Row(
                                children: [
                                  Image.asset(
                                    crop["imagePath"],
                                    width: 40,
                                    height: 40,
                                    errorBuilder: (_, __, ___) =>
                                        const Icon(Icons.spa_rounded, size: 40),
                                  ),

                                  const SizedBox(width: 14),

                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          crop["name"],
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          crop["season"],
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey.shade700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- SHIMMER ----------------
  Widget _buildShimmer() {
    return Shimmer.fromColors(
      baseColor: const Color.fromARGB(255, 240, 253, 244),
      highlightColor: const Color.fromARGB(255, 197, 255, 225),
      child: Column(
        children: List.generate(
          6,
          (index) => Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            height: 72,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFEDE7F6),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
    );
  }
}
