// ignore_for_file: deprecated_member_use, library_private_types_in_public_api

import 'package:flutter/material.dart';

// Crop Recommendation Screen — now returns TOP 3 recommendations (with confidence)
class CropRecommendationScreen extends StatefulWidget {
  const CropRecommendationScreen({super.key});

  @override
  _CropRecommendationScreenState createState() =>
      _CropRecommendationScreenState();
}

class _CropRecommendationScreenState extends State<CropRecommendationScreen> {
  final _formKey = GlobalKey<FormState>();
  List<Map<String, String>>?
  _recommendations; // Each map: {'crop', 'details', 'score'}
  final TextEditingController _nController = TextEditingController();
  final TextEditingController _pController = TextEditingController();
  final TextEditingController _kController = TextEditingController();
  final TextEditingController _tempController = TextEditingController();
  final TextEditingController _humidityController = TextEditingController();
  final TextEditingController _phController = TextEditingController();
  final TextEditingController _rainfallController = TextEditingController();

  // Define the custom colors based on the ARGB values
  static const Color primaryGreen = Color.fromARGB(255, 5, 150, 105);
  static const Color backgroundColor = Color.fromARGB(255, 240, 253, 244);

  @override
  void dispose() {
    _nController.dispose();
    _pController.dispose();
    _kController.dispose();
    _tempController.dispose();
    _humidityController.dispose();
    _phController.dispose();
    _rainfallController.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------------
  // ML-like simulated crop range database (now extended to ~27 crops)
  // Each crop: N, P, K, Temp, Humidity, pH, Rainfall, details
  final Map<String, Map<String, dynamic>> _mlCropData = {
    // existing crops
    'Rice 🍚': {
      'N': [70, 100],
      'P': [35, 50],
      'K': [35, 50],
      'Temp': [25, 35],
      'Humidity': [70, 90],
      'pH': [5.5, 6.5],
      'Rainfall': [200, 300],
      'details':
          'Rice requires high NPK values (especially N), high rainfall, and warm, humid conditions. Maintain water levels.',
    },
    'Maize 🌽': {
      'N': [60, 80],
      'P': [30, 60],
      'K': [20, 40],
      'Temp': [20, 30],
      'Humidity': [60, 80],
      'pH': [5.5, 7.0],
      'Rainfall': [50, 100],
      'details':
          'Maize thrives in a wide range of conditions, preferring moderate NPK, warm temperatures, and moderate rainfall.',
    },
    'Kidney Beans (Rajma) 🌱': {
      'N': [10, 30],
      'P': [60, 80],
      'K': [60, 80],
      'Temp': [18, 25],
      'Humidity': [60, 75],
      'pH': [6.0, 7.5],
      'Rainfall': [50, 150],
      'details':
          'Kidney Beans are leguminous, requiring lower N but high P and K for strong pod development. Prefers moderate temperatures.',
    },
    'Moth Beans 🌾': {
      'N': [0, 20],
      'P': [20, 40],
      'K': [20, 40],
      'Temp': [25, 35],
      'Humidity': [30, 50],
      'pH': [7.0, 8.0],
      'Rainfall': [30, 70],
      'details':
          'Moth Beans are extremely drought-tolerant, requiring low NPK and thriving in high heat and low humidity. Perfect for arid regions.',
    },
    'Apple 🍎': {
      'N': [20, 30],
      'P': [100, 120],
      'K': [100, 120],
      'Temp': [10, 20],
      'Humidity': [65, 80],
      'pH': [6.0, 7.0],
      'Rainfall': [60, 120],
      'details':
          'Apple requires high P and K for flowering and fruiting, a lower temperature for chilling, and moderate humidity/rainfall.',
    },
    'Banana 🍌': {
      'N': [80, 110],
      'P': [70, 90],
      'K': [40, 60],
      'Temp': [25, 35],
      'Humidity': [75, 85],
      'pH': [6.0, 7.0],
      'Rainfall': [100, 200],
      'details':
          'Banana needs high N, P, and K, high temperature, high humidity, and plenty of rain. Sensitive to cold.',
    },

    // 20 additional standard Indian crops (Option A)
    'Wheat 🌾': {
      'N': [40, 80],
      'P': [20, 50],
      'K': [20, 60],
      'Temp': [10, 25],
      'Humidity': [50, 75],
      'pH': [6.0, 7.5],
      'Rainfall': [30, 90],
      'details':
          'Wheat prefers cooler temperatures during growth, moderate N, and well-drained soils. Timely irrigation helps especially in grain filling.',
    },
    'Sugarcane 🍬': {
      'N': [100, 140],
      'P': [40, 60],
      'K': [80, 140],
      'Temp': [20, 35],
      'Humidity': [70, 90],
      'pH': [5.5, 7.0],
      'Rainfall': [100, 200],
      'details':
          'Sugarcane is a heavy feeder needing large amounts of N and K; requires warm, humid climates and consistent water supply.',
    },
    'Cotton 🧵': {
      'N': [40, 80],
      'P': [40, 60],
      'K': [30, 70],
      'Temp': [20, 35],
      'Humidity': [50, 75],
      'pH': [6.0, 8.0],
      'Rainfall': [50, 100],
      'details':
          'Cotton prefers a warm climate, moderate rainfall, and does well on well-drained soils. Balanced NPK supports fiber development.',
    },
    'Barley 🌾': {
      'N': [30, 60],
      'P': [20, 50],
      'K': [20, 50],
      'Temp': [10, 25],
      'Humidity': [40, 70],
      'pH': [6.0, 7.5],
      'Rainfall': [30, 80],
      'details':
          'Barley tolerates cooler climates and low to moderate rainfall. Good for crop rotation to break pest cycles.',
    },
    'Groundnut 🥜': {
      'N': [20, 40],
      'P': [60, 80],
      'K': [50, 80],
      'Temp': [20, 30],
      'Humidity': [60, 80],
      'pH': [5.5, 6.5],
      'Rainfall': [50, 100],
      'details':
          'Groundnut (peanut) requires sandy loam soils, higher P and K for pod development, and moderate rainfall.',
    },
    'Mustard 🌻': {
      'N': [40, 60],
      'P': [30, 60],
      'K': [20, 40],
      'Temp': [10, 25],
      'Humidity': [40, 70],
      'pH': [6.0, 7.5],
      'Rainfall': [20, 70],
      'details':
          'Mustard grows well in cool to moderate climates; avoid waterlogging. Balanced nutrients help oil content.',
    },
    'Grapes 🍇': {
      'N': [20, 40],
      'P': [60, 90],
      'K': [80, 120],
      'Temp': [15, 30],
      'Humidity': [50, 75],
      'pH': [6.0, 7.5],
      'Rainfall': [40, 90],
      'details':
          'Grapes require good drainage, higher P and K for fruiting and sugar accumulation. Pruning and trellising improve yields.',
    },
    'Mango 🥭': {
      'N': [50, 90],
      'P': [30, 50],
      'K': [60, 100],
      'Temp': [20, 35],
      'Humidity': [50, 80],
      'pH': [5.5, 7.5],
      'Rainfall': [60, 120],
      'details':
          'Mango needs warm dry conditions during flowering and moderate rainfall. Higher K supports fruit quality and shelf life.',
    },
    'Papaya 🧡': {
      'N': [50, 80],
      'P': [30, 60],
      'K': [40, 80],
      'Temp': [20, 35],
      'Humidity': [60, 85],
      'pH': [5.5, 7.0],
      'Rainfall': [80, 200],
      'details':
          'Papaya grows quickly and needs high N early, and balanced P/K for fruiting. Sensitive to waterlogging—good drainage is essential.',
    },
    'Tomato 🍅': {
      'N': [40, 80],
      'P': [50, 80],
      'K': [40, 80],
      'Temp': [18, 30],
      'Humidity': [60, 80],
      'pH': [5.5, 7.0],
      'Rainfall': [60, 120],
      'details':
          'Tomato prefers warm daytime temps and cool nights. Balanced nutrients and steady moisture produce high yields.',
    },
    'Onion 🧅': {
      'N': [40, 70],
      'P': [20, 60],
      'K': [30, 60],
      'Temp': [12, 25],
      'Humidity': [60, 80],
      'pH': [6.0, 7.5],
      'Rainfall': [40, 100],
      'details':
          'Onions prefer well-drained soils and a cooler maturation period. Avoid excess nitrogen late in bulb formation.',
    },
    'Potato 🥔': {
      'N': [80, 120],
      'P': [40, 80],
      'K': [80, 140],
      'Temp': [10, 25],
      'Humidity': [60, 80],
      'pH': [5.5, 6.8],
      'Rainfall': [60, 120],
      'details':
          'Potatoes require high N and K; cool temperatures and consistent moisture; susceptible to late blight in humid conditions.',
    },
    'Lentil 🌱': {
      'N': [10, 30],
      'P': [20, 40],
      'K': [20, 40],
      'Temp': [10, 25],
      'Humidity': [40, 70],
      'pH': [6.0, 7.5],
      'Rainfall': [30, 70],
      'details':
          'Lentils fix nitrogen and are suited to cooler climates. Low input crop; helps in crop rotations.',
    },
    'Chickpea (Gram) 🌾': {
      'N': [10, 30],
      'P': [30, 60],
      'K': [20, 50],
      'Temp': [10, 30],
      'Humidity': [30, 65],
      'pH': [6.0, 8.0],
      'Rainfall': [20, 60],
      'details':
          'Chickpea tolerates semi-arid regions and poor soils; needs low to moderate rainfall and well-drained soil.',
    },
    'Soybean 🌿': {
      'N': [20, 50],
      'P': [40, 80],
      'K': [40, 80],
      'Temp': [20, 30],
      'Humidity': [60, 80],
      'pH': [6.0, 7.5],
      'Rainfall': [50, 100],
      'details':
          'Soybean is a legume with moderate needs; good for rotations and soil nitrogen. Requires warm temperatures and timely rain.',
    },
    'Sesame (Til) 🌾': {
      'N': [10, 30],
      'P': [20, 50],
      'K': [20, 50],
      'Temp': [25, 35],
      'Humidity': [30, 60],
      'pH': [5.5, 7.5],
      'Rainfall': [20, 60],
      'details':
          'Sesame is drought-tolerant, grows in light soils, and needs warm temperatures; low to moderate nutrition requirements.',
    },
    'Sunflower 🌻': {
      'N': [40, 80],
      'P': [40, 80],
      'K': [40, 80],
      'Temp': [20, 30],
      'Humidity': [30, 60],
      'pH': [6.0, 7.5],
      'Rainfall': [30, 80],
      'details':
          'Sunflower prefers full sun and moderate rainfall; balanced fertilization helps seed quality and oil content.',
    },
    'Jowar (Sorghum) 🌾': {
      'N': [30, 60],
      'P': [20, 50],
      'K': [20, 60],
      'Temp': [25, 35],
      'Humidity': [30, 60],
      'pH': [6.0, 8.0],
      'Rainfall': [30, 100],
      'details':
          'Jowar is drought-tolerant, survives in semi-arid regions; moderate nutrition and high temperatures are fine.',
    },
    'Bajra (Pearl Millet) 🌾': {
      'N': [20, 50],
      'P': [15, 40],
      'K': [15, 40],
      'Temp': [25, 40],
      'Humidity': [20, 50],
      'pH': [6.0, 8.0],
      'Rainfall': [20, 80],
      'details':
          'Bajra is hardy and heat-tolerant; low input crop commonly grown in arid regions.',
    },
    'Tea 🍃': {
      'N': [50, 100],
      'P': [40, 80],
      'K': [40, 80],
      'Temp': [15, 25],
      'Humidity': [70, 90],
      'pH': [4.5, 6.5],
      'Rainfall': [150, 300],
      'details':
          'Tea needs acidic soils and high rainfall/humidity; frequent pruning and careful nutrient management improve quality.',
    },

    // Default entry (used as fallback details)
    'Default': {
      'details':
          'The entered conditions do not closely match any of the crops in our database. Please check your values or try nearby ranges.',
    },
  };

  // ------------------------------------------------------------------
  // Predict top N crops (we use top 3). Returns List of maps with crop, details, score (0..1)
  List<Map<String, dynamic>> _predictTopNCrops(
    double n,
    double p,
    double k,
    double temp,
    double humidity,
    double ph,
    double rainfall, {
    int topN = 3,
  }) {
    final List<Map<String, dynamic>> scored = [];
    const int totalCriteria = 7;

    for (var entry in _mlCropData.entries) {
      if (entry.key == 'Default') continue;
      final data = entry.value;
      int matchedCriteria = 0;

      if (n >= data['N'][0] && n <= data['N'][1]) matchedCriteria++;
      if (p >= data['P'][0] && p <= data['P'][1]) matchedCriteria++;
      if (k >= data['K'][0] && k <= data['K'][1]) matchedCriteria++;
      if (temp >= data['Temp'][0] && temp <= data['Temp'][1]) matchedCriteria++;
      if (humidity >= data['Humidity'][0] && humidity <= data['Humidity'][1]) {
        matchedCriteria++;
      }
      if (ph >= data['pH'][0] && ph <= data['pH'][1]) matchedCriteria++;
      if (rainfall >= data['Rainfall'][0] && rainfall <= data['Rainfall'][1]) {
        matchedCriteria++;
      }

      double score = matchedCriteria / totalCriteria;

      // For better ranking when scores are tied, we also compute a proximity score
      // This proximity gently rewards crops whose numeric ranges are closer to input values.
      double proximity = 0.0;
      // N,P,K proximity (normalized)
      proximity += _proximityScore(n, data['N'][0], data['N'][1]);
      proximity += _proximityScore(p, data['P'][0], data['P'][1]);
      proximity += _proximityScore(k, data['K'][0], data['K'][1]);
      proximity += _proximityScore(temp, data['Temp'][0], data['Temp'][1]);
      proximity += _proximityScore(
        humidity,
        data['Humidity'][0],
        data['Humidity'][1],
      );
      proximity += _proximityScore(ph, data['pH'][0], data['pH'][1]);
      proximity += _proximityScore(
        rainfall,
        data['Rainfall'][0],
        data['Rainfall'][1],
      );
      proximity = proximity / totalCriteria; // normalized

      // Final combined score: weighted (match coverage heavier + proximity)
      double combinedScore = (0.75 * score) + (0.25 * proximity);

      scored.add({
        'crop': entry.key,
        'details': data['details'] as String,
        'score': combinedScore, // 0..1
      });
    }

    scored.sort(
      (a, b) => (b['score'] as double).compareTo(a['score'] as double),
    );

    // If less crops than topN, return all; else return topN
    return scored.take(topN).toList();
  }

  // Helper to compute proximity (0..1), returns 1 if inside range, otherwise decays with distance
  double _proximityScore(double value, num low, num high) {
    final double l = low.toDouble();
    final double h = high.toDouble();
    if (value >= l && value <= h) return 1.0;
    // if outside, compute relative distance normalized by range width + 1 to avoid divide by zero
    final double center = (l + h) / 2.0;
    final double rangeHalf = ((h - l).abs() / 2.0).clamp(1.0, double.infinity);
    final double dist = (value - center).abs();
    final double score = (1.0 / (1.0 + (dist / rangeHalf)));
    // clamp 0..1
    return score.clamp(0.0, 1.0);
  }

  // ------------------------------------------------------------------
  void _recommendCrop() {
    if (_formKey.currentState!.validate()) {
      final double n = double.parse(_nController.text);
      final double p = double.parse(_pController.text);
      final double k = double.parse(_kController.text);
      final double temp = double.parse(_tempController.text);
      final double humidity = double.parse(_humidityController.text);
      final double ph = double.parse(_phController.text);
      final double rainfall = double.parse(_rainfallController.text);

      final List<Map<String, dynamic>> top = _predictTopNCrops(
        n,
        p,
        k,
        temp,
        humidity,
        ph,
        rainfall,
        topN: 3,
      );

      // Format into strings for UI and include percentage
      final List<Map<String, String>> formatted = top.map((m) {
        final double score = (m['score'] as double).clamp(0.0, 1.0);
        final int percent = (score * 100).round();
        return {
          'crop': m['crop'] as String,
          'details': m['details'] as String,
          'score': percent.toString(), // percent string
        };
      }).toList();

      _setResult(formatted);
    }
  }

  void _setResult(List<Map<String, String>> recs) {
    setState(() {
      _recommendations = recs;
    });
  }

  // --- UI Component for Result Card (Updated to show top 3) ---
  Widget _buildResultCard() {
    if (_recommendations == null || _recommendations!.isEmpty) {
      return const SizedBox.shrink();
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      transitionBuilder: (Widget child, Animation<double> animation) {
        return ScaleTransition(
          scale: animation,
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      child: Card(
        key: const ValueKey<int>(1),
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15.0),
        ),
        margin: const EdgeInsets.symmetric(vertical: 24.0),
        color: primaryGreen.withOpacity(0.08),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '✅ ML Top Recommendations',
                style: TextStyle(
                  fontSize: 14,
                  color: primaryGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              // Display each recommendation
              for (var i = 0; i < _recommendations!.length; i++) ...[
                _buildSingleRecommendationTile(_recommendations![i], i + 1),
                const SizedBox(height: 12),
              ],
              const Divider(color: primaryGreen, height: 8, thickness: 1),
              const SizedBox(height: 8),
              const Text(
                'Notes:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'The percentage shows estimated match confidence based on how many parameters fell within learned ranges and numeric proximity. Use as guidance and combine with local knowledge.',
                style: TextStyle(fontSize: 13, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSingleRecommendationTile(Map<String, String> rec, int rank) {
    final String crop = rec['crop'] ?? 'Unknown';
    final String details = rec['details'] ?? '';
    final String score = rec['score'] ?? '0';

    // Color code by confidence
    final int s = int.tryParse(score) ?? 0;
    Color badgeColor;
    if (s >= 75) {
      badgeColor = Colors.green;
    } else if (s >= 40) {
      badgeColor = Colors.orange;
    } else {
      badgeColor = Colors.redAccent;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Rank badge
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: badgeColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: badgeColor.withOpacity(0.4)),
          ),
          alignment: Alignment.center,
          child: Text(
            '#$rank',
            style: TextStyle(color: badgeColor, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 12),
        // Crop + details
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$crop  •  $score%',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: primaryGreen,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                details,
                style: const TextStyle(fontSize: 14, color: Colors.black54),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --- Main Build Method ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text('Smart Crop Recommendation'),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
        backgroundColor: primaryGreen,
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Text(
                'Enter your soil and environmental data to get the best crop suggestions (Top 3). All values are required.',
                style: TextStyle(fontSize: 16, color: Colors.black54),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              _buildInputField('Nitrogen (N) Ratio', _nController, 'Ratio'),
              _buildInputField('Phosphorus (P) Ratio', _pController, 'Ratio'),
              _buildInputField('Potassium (K) Ratio', _kController, 'Ratio'),
              _buildInputField('Temperature', _tempController, '°C'),
              _buildInputField('Humidity', _humidityController, '%'),
              _buildInputField('pH Value', _phController, ''),
              _buildInputField('Rainfall', _rainfallController, 'mm'),
              const SizedBox(height: 22),
              ElevatedButton.icon(
                onPressed: _recommendCrop,
                icon: const Icon(Icons.psychology_alt),
                label: const Text('ANALYZE & RECOMMEND (ML)'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18.0),
                  textStyle: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              _buildResultCard(),
            ],
          ),
        ),
      ),
    );
  }

  // --- UI Component for Input Fields ---
  Widget _buildInputField(
    String label,
    TextEditingController controller,
    String suffix,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          suffixText: suffix,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: primaryGreen, width: 2),
          ),
          prefixIcon: _getIconForLabel(label),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter a value for $label';
          }
          final double? parsedValue = double.tryParse(value);
          if (parsedValue == null) {
            return 'Please enter a valid number';
          }
          if (label.contains('pH') && (parsedValue < 0 || parsedValue > 14)) {
            return 'pH must be between 0 and 14';
          }
          return null;
        },
      ),
    );
  }

  // --- Utility for Input Field Icons ---
  Icon _getIconForLabel(String label) {
    switch (label) {
      case 'Nitrogen (N) Ratio':
      case 'Phosphorus (P) Ratio':
      case 'Potassium (K) Ratio':
        return const Icon(Icons.science, color: primaryGreen);
      case 'Temperature':
        return const Icon(Icons.thermostat, color: primaryGreen);
      case 'Humidity':
        return const Icon(Icons.cloud_queue, color: primaryGreen);
      case 'pH Value':
        return const Icon(Icons.grain, color: primaryGreen);
      case 'Rainfall':
        return const Icon(Icons.umbrella, color: primaryGreen);
      default:
        return const Icon(Icons.grass, color: primaryGreen);
    }
  }
}
