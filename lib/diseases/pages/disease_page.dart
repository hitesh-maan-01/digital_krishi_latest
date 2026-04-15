// ignore_for_file: depend_on_referenced_packages, deprecated_member_use, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../services/gemini_service.dart';
import '../models/prediction_result.dart';

class DiseasePage extends StatefulWidget {
  const DiseasePage({super.key});

  @override
  State<DiseasePage> createState() => _DiseasePageState();
}

class _DiseasePageState extends State<DiseasePage>
    with TickerProviderStateMixin {
  File? _pickedImage;
  PredictionResult? _predictionResult;
  bool _isAnalyzing = false;
  String? _errorMessage;

  late AnimationController _scanAnimationController;
  final ImagePicker _picker = ImagePicker();
  final GeminiService _geminiService = GeminiService();
  final FlutterTts _tts = FlutterTts();

  // Branding Colors
  final Color primaryGreen = const Color(0xFF059669);
  final Color accentGreen = const Color(0xFF10B981);

  @override
  void initState() {
    super.initState();
    _scanAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
  }

  @override
  void dispose() {
    _scanAnimationController.dispose();
    _tts.stop();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _pickedImage = File(image.path);
          _predictionResult = null;
          _errorMessage = null;
        });
      }
    } catch (e) {
      _showSnackBar('Error picking image: $e');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _analyzeImage() async {
    if (_pickedImage == null) return;

    setState(() {
      _isAnalyzing = true;
      _predictionResult = null;
      _errorMessage = null;
    });

    _scanAnimationController.repeat(reverse: true);

    try {
      final result = await _geminiService.analyzeImage(_pickedImage!);
      if (mounted) {
        setState(() {
          _predictionResult = result;
          _isAnalyzing = false;
          if (result == null) {
            _errorMessage = 'Could not analyze image. Try again.';
          }
        });
      }
    } catch (e) {
      setState(() {
        _isAnalyzing = false;
        _errorMessage = 'Error: $e';
      });
    }
    _scanAnimationController.stop();
  }

  Future<void> _speakResult() async {
    if (_predictionResult == null) return;
    await _tts.setLanguage("hi-IN");
    String text = _predictionResult!.isHealthy
        ? "${_predictionResult!.crop} पौधा स्वस्थ है।"
        : "फसल ${_predictionResult!.crop}. बीमारी ${_predictionResult!.condition}.";
    await _tts.speak(text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Plant Health AI',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: primaryGreen,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildImageCard(),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  _buildActionButtons(),
                  const SizedBox(height: 24),
                  _buildResultSection(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageCard() {
    return Container(
      width: double.infinity,
      height: 300,
      decoration: BoxDecoration(
        color: primaryGreen,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Container(
            width: 260,
            height: 240,
            color: Colors.white.withOpacity(0.2),
            child: Stack(
              children: [
                _pickedImage != null
                    ? Image.file(
                        _pickedImage!,
                        fit: BoxFit.cover,
                        width: 260,
                        height: 240,
                      )
                    : const Center(
                        child: Icon(
                          Icons.eco_outlined,
                          size: 80,
                          color: Colors.white70,
                        ),
                      ),
                if (_isAnalyzing) _buildScannerOverlay(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScannerOverlay() {
    return AnimatedBuilder(
      animation: _scanAnimationController,
      builder: (context, child) {
        return Stack(
          children: [
            Position(
              top: _scanAnimationController.value * 240,
              child: Container(
                width: 260,
                height: 4,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withOpacity(0),
                      Colors.greenAccent,
                      Colors.white.withOpacity(0),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildActionButtons() {
    if (_pickedImage == null) {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                foregroundColor: primaryGreen,
              ),
              onPressed: () => _pickImage(ImageSource.gallery),
              icon: const Icon(Icons.photo_library),
              label: const Text("Gallery"),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: primaryGreen,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed: () => _pickImage(ImageSource.camera),
              icon: const Icon(Icons.camera_alt),
              label: const Text("Camera"),
            ),
          ),
        ],
      );
    }

    return _isAnalyzing
        ? const CircularProgressIndicator()
        : SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: accentGreen,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              onPressed: _analyzeImage,
              icon: const Icon(Icons.analytics_outlined),
              label: const Text("Run Analysis", style: TextStyle(fontSize: 16)),
            ),
          );
  }

  Widget _buildResultSection() {
    if (_errorMessage != null) {
      return Card(
        color: Colors.red[50],
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            _errorMessage!,
            style: const TextStyle(color: Colors.red),
          ),
        ),
      );
    }

    if (_predictionResult == null) {
      return Opacity(
        opacity: 0.5,
        child: Column(
          children: [
            const Icon(Icons.assignment_late_outlined, size: 48),
            const SizedBox(height: 8),
            const Text("Upload an image to start detection"),
          ],
        ),
      );
    }

    final res = _predictionResult!;
    return Column(
      children: [
        _buildStatusBadge(res.isHealthy),
        const SizedBox(height: 16),
        _infoCard("Crop Type", res.crop, Icons.agriculture, Colors.blue),
        _infoCard(
          "Condition",
          res.condition,
          Icons.label_important,
          Colors.orange,
        ),
        _detailSection(
          "Treatment",
          res.treatment,
          Icons.medication,
          Colors.green,
        ),
        _detailSection(
          "Prevention",
          res.prevention,
          Icons.security,
          Colors.teal,
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: Colors.blueGrey),
          onPressed: _speakResult,
          icon: const Icon(Icons.volume_up),
          label: const Text("Listen in Hindi"),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(bool healthy) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      decoration: BoxDecoration(
        color: healthy ? Colors.green[100] : Colors.red[100],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        healthy ? "HEALTHY" : "DISEASE DETECTED",
        style: TextStyle(
          color: healthy ? Colors.green[800] : Colors.red[800],
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _infoCard(String label, String value, IconData icon, Color color) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
    );
  }

  Widget _detailSection(
    String title,
    String content,
    IconData icon,
    Color color,
  ) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(fontWeight: FontWeight.bold, color: color),
              ),
            ],
          ),
          const Divider(),
          Text(
            content.isEmpty ? "No data available" : content,
            style: const TextStyle(height: 1.5),
          ),
        ],
      ),
    );
  }
}

// Simple Helper for the animation positioning
class Position extends StatelessWidget {
  final double top;
  final Widget child;
  const Position({super.key, required this.top, required this.child});
  @override
  Widget build(BuildContext context) =>
      Positioned(top: top, left: 0, right: 0, child: child);
}
