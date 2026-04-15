class PredictionResult {
  final String className;
  final double confidence;
  final String crop;
  final String condition;
  final bool isHealthy;

  // ✅ NEW FIELDS
  final String diseaseDetails;
  final String treatment;
  final String prevention;

  final List<Prediction> topPredictions;

  PredictionResult({
    required this.className,
    required this.confidence,
    required this.crop,
    required this.condition,
    required this.isHealthy,
    required this.diseaseDetails,
    required this.treatment,
    required this.prevention,
    required this.topPredictions,
  });

  /// 🔥 Factory for Gemini API response
  factory PredictionResult.fromGeminiJson(Map<String, dynamic> json) {
    return PredictionResult(
      className: json["condition"] ?? "Unknown",
      confidence: (json["confidence"] ?? 90).toDouble(),
      crop: _formatText(json["crop"] ?? "Unknown"),
      condition: _formatText(json["condition"] ?? "Unknown"),
      isHealthy: json["isHealthy"] ?? false,
      diseaseDetails: json["disease_details"] ?? "",
      treatment: json["treatment"] ?? "",
      prevention: json["prevention"] ?? "",
      topPredictions: [
        Prediction(
          className: json["condition"] ?? "Unknown",
          confidence: (json["confidence"] ?? 90).toDouble(),
          index: 0,
        ),
      ],
    );
  }

  /// 🔤 Format text nicely (Capitalize words)
  static String _formatText(String text) {
    return text
        .split('_')
        .map(
          (word) =>
              word.isNotEmpty ? word[0].toUpperCase() + word.substring(1) : '',
        )
        .join(' ');
  }

  /// 📄 Description for UI
  String get description {
    if (isHealthy) {
      return 'The $crop plant appears healthy. No disease detected.';
    } else {
      return 'Disease detected: $condition. Immediate attention recommended.';
    }
  }
}

class Prediction {
  final String className;
  final double confidence;
  final int index;

  Prediction({
    required this.className,
    required this.confidence,
    required this.index,
  });
}
