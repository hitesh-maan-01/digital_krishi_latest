// ignore_for_file: depend_on_referenced_packages, use_build_context_synchronously

import 'dart:math';
import 'package:digital_krishi/main.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const Color _primaryGreen = Color(0xFF4CAF50);
const Color _darkGreen = Color(0xFF388E3C);
const String _bgImagePath = 'assets/log_page/plants_bg.jpg';

class PhoneLoginPage extends StatefulWidget {
  const PhoneLoginPage({super.key});

  @override
  State<PhoneLoginPage> createState() => _PhoneLoginPageState();
}

class _PhoneLoginPageState extends State<PhoneLoginPage> {
  final phoneController = TextEditingController();
  final otpController = TextEditingController();
  bool loading = false;
  bool otpSent = false;

  // Generate 6-digit OTP
  String generateOTP() {
    final random = Random();
    return (100000 + random.nextInt(900000)).toString();
  }

  Future<void> sendOTP() async {
    if (phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter phone number')),
      );
      return;
    }

    setState(() => loading = true);
    try {
      final phone = '+91${phoneController.text.trim()}';
      final otp = generateOTP();

      final supabase = Supabase.instance.client;

      // Store OTP in database with 5-minute expiry
      await supabase.from('otp_verifications').upsert({
        'phone': phone,
        'otp': otp,
        'created_at': DateTime.now().toIso8601String(),
        'expires_at': DateTime.now().add(const Duration(minutes: 5)).toIso8601String(),
        'verified': false,
      });

      // Send OTP via Supabase Edge Function (secure!)
      final response = await supabase.functions.invoke(
        'send-otp',
        body: {
          'phone': phone,
          'otp': otp,
        },
      );

      if (response.status != 200) {
        throw Exception(response.data['error'] ?? 'Failed to send OTP');
      }

      setState(() => otpSent = true);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('OTP sent! Check your messages.'),
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send OTP: ${e.toString()}')),
        );
      }
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> verifyOTP() async {
    if (otpController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter OTP')),
      );
      return;
    }

    setState(() => loading = true);
    try {
      final supabase = Supabase.instance.client;
      final phone = '+91${phoneController.text.trim()}';
      final enteredOTP = otpController.text.trim();

      // Verify OTP from database
      final otpRecord = await supabase
          .from('otp_verifications')
          .select()
          .eq('phone', phone)
          .eq('otp', enteredOTP)
          .eq('verified', false)
          .maybeSingle();

      if (otpRecord == null) {
        throw Exception('Invalid OTP');
      }

      // Check if OTP expired
      final expiresAt = DateTime.parse(otpRecord['expires_at']);
      if (DateTime.now().isAfter(expiresAt)) {
        throw Exception('OTP expired. Please request a new one.');
      }

      // Mark OTP as verified
      await supabase
          .from('otp_verifications')
          .update({'verified': true})
          .eq('phone', phone)
          .eq('otp', enteredOTP);

      // Check if user profile exists
      final userCheck = await supabase
          .from('farmer_profiles')
          .select()
          .eq('contact_number', phone)
          .maybeSingle();

      if (userCheck == null) {
        // Create new user profile
        await supabase.from('farmer_profiles').insert({
          'contact_number': phone,
          'language': 'Malayalam',
        });
      }

      if (context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainScreen()),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Verification failed: ${e.toString()}')),
        );
      }
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          // Background Image
          Image.asset(
            _bgImagePath,
            fit: BoxFit.cover,
            height: double.infinity,
            width: double.infinity,
          ),

          // White Card with shadow
          Positioned.fill(
            top: MediaQuery.of(context).size.height * 0.25,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(40),
                  topRight: Radius.circular(40),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32.0,
                  vertical: 24.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Back Button
                    InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      child: const Icon(
                        Icons.arrow_back_ios,
                        color: Colors.black,
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Title
                    const Text(
                      'Phone Login',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: _primaryGreen,
                      ),
                    ),
                    Text(
                      otpSent
                          ? 'Enter the OTP sent to your phone'
                          : 'Login with your phone number',
                      style: const TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                    const SizedBox(height: 40),

                    // Phone Number Field
                    TextField(
                      controller: phoneController,
                      enabled: !otpSent,
                      decoration: InputDecoration(
                        labelText: 'Phone Number',
                        border: const UnderlineInputBorder(),
                        prefixText: '+91 ',
                        suffixIcon: const Icon(
                          Icons.phone_outlined,
                          color: Colors.grey,
                        ),
                        floatingLabelStyle: const TextStyle(color: _darkGreen),
                        focusedBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(color: _darkGreen),
                        ),
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 24),

                    // OTP Field (shown after OTP is sent)
                    if (otpSent) ...[
                      TextField(
                        controller: otpController,
                        decoration: InputDecoration(
                          labelText: 'Enter OTP',
                          border: const UnderlineInputBorder(),
                          suffixIcon: const Icon(
                            Icons.lock_outline,
                            color: Colors.grey,
                          ),
                          floatingLabelStyle: const TextStyle(color: _darkGreen),
                          focusedBorder: const UnderlineInputBorder(
                            borderSide: BorderSide(color: _darkGreen),
                          ),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 16),

                      // Resend OTP
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: loading ? null : sendOTP,
                          child: const Text(
                            'Resend OTP',
                            style: TextStyle(color: _darkGreen),
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 32),

                    // Action Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: loading
                            ? null
                            : (otpSent ? verifyOTP : sendOTP),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _darkGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 2,
                        ),
                        child: loading
                            ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                            : Text(
                          otpSent ? 'Verify OTP' : 'Send OTP',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Back to email login
                    Center(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text(
                          'Login with Email instead',
                          style: TextStyle(
                            color: _darkGreen,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // App Logo
          Positioned(
            top: MediaQuery.of(context).padding.top + 30,
            left: 0,
            right: 0,
            child: const Center(
              child: Icon(
                Icons.filter_vintage,
                size: 40,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    phoneController.dispose();
    otpController.dispose();
    super.dispose();
  }
}