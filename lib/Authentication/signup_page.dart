// ignore_for_file: depend_on_referenced_packages, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_page.dart'; // Import to link back

// --- Shared Constants for Theme ---
const Color _primaryGreen = Color(0xFF4CAF50); // Lighter Green
const Color _darkGreen = Color(0xFF388E3C); // Darker Green (for buttons)
const String _bgImagePath =
    'assets/log_page/plants_bg.jpg'; // Path to your background image

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});
  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final lastNameController = TextEditingController();

  final confirmPasswordController =
      TextEditingController(); // Added Confirm Password
  // Add after line 17 (after confirmPasswordController)
  final phoneController = TextEditingController();
  bool loading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  Future<void> signup() async {
    // Validation
    if (passwordController.text.trim() !=
        confirmPasswordController.text.trim()) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Passwords do not match.')),
        );
      }
      return;
    }

    setState(() => loading = true);
    try {
      final supabase = Supabase.instance.client;

      // Sign up with metadata - trigger will auto-create profile
      final authResponse = await supabase.auth.signUp(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
        // phone: phoneController.text.trim().isNotEmpty
        //     ? phoneController.text.trim()
        //     : null,
        data: {
          'name':
              '${nameController.text.trim()} ${lastNameController.text.trim()}', // Combined name
          'language': 'Malayalam', // Default language
        },
        // emailRedirectTo: 'digitalkrishi://login-callback', // Your app deep link
      );

      if (authResponse.user != null) {
        if (context.mounted) {
          // Show email verification message
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => AlertDialog(
              title: const Text('Verify Your Email'),
              content: Text(
                'We\'ve sent a verification email to:\n${emailController.text.trim()}\n\n'
                'Click the link in the email to verify your account. Once verified, you can log in!',
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // Close dialog
                    // Navigate back to login page instead of MainScreen
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginPage()),
                    );
                  },
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        }
      }
    } on AuthException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Signup failed: ${e.message}')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Signup failed: $e')));
      }
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    lastNameController.dispose(); // Add this
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset:
          false, // Prevents overflow when keyboard appears
      body: Stack(
        children: [
          // 1. Background Image
          Image.asset(
            _bgImagePath, // Replace with your actual asset path
            fit: BoxFit.cover,
            height: double.infinity,
            width: double.infinity,
          ),

          // 2. White Card with Curved Top
          Positioned.fill(
            top: MediaQuery.of(context).size.height * 0.25, // Start 25% down
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(40),
                  topRight: Radius.circular(40),
                ),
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
                      onTap: () => Navigator.of(context).pop(), // Go back
                      child: const Icon(
                        Icons.arrow_back_ios,
                        color: Colors.black,
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Register Text
                    const Text(
                      'Register',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: _primaryGreen,
                      ),
                    ),
                    const Text(
                      'Create your new account',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                    const SizedBox(height: 40),

                    // First Name Field
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'First Name',
                        border: UnderlineInputBorder(),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: _darkGreen),
                        ),
                        floatingLabelStyle: TextStyle(color: _darkGreen),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Last Name Field - Placeholder, assuming design uses two name fields
                    TextField(
                      controller: lastNameController, // Add this line
                      decoration: const InputDecoration(
                        labelText: 'Last Name',
                        border: UnderlineInputBorder(),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: _darkGreen),
                        ),
                        floatingLabelStyle: TextStyle(color: _darkGreen),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Email Field
                    TextField(
                      controller: emailController,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        border: UnderlineInputBorder(),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: _darkGreen),
                        ),
                        floatingLabelStyle: TextStyle(color: _darkGreen),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Password Field
                    TextField(
                      controller: passwordController,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        border: const UnderlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: Colors.grey,
                          ),
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                        ),
                        focusedBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(color: _darkGreen),
                        ),
                        floatingLabelStyle: const TextStyle(color: _darkGreen),
                      ),
                      obscureText: _obscurePassword,
                    ),
                    const SizedBox(height: 24),

                    // Confirm Password Field
                    TextField(
                      controller: confirmPasswordController,
                      decoration: InputDecoration(
                        labelText: 'Confirm Password',
                        border: const UnderlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureConfirmPassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: Colors.grey,
                          ),
                          onPressed: () => setState(
                            () => _obscureConfirmPassword =
                                !_obscureConfirmPassword,
                          ),
                        ),
                        focusedBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(color: _darkGreen),
                        ),
                        floatingLabelStyle: const TextStyle(color: _darkGreen),
                      ),
                      obscureText: _obscureConfirmPassword,
                    ),
                    const SizedBox(height: 32),

                    // Terms and Privacy Policy
                    Padding(
                      padding: const EdgeInsets.only(bottom: 24.0),
                      child: Text(
                        'By signing you agree to our Terms of use and privacy policy.',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    // Sign Up Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: loading ? null : signup,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _darkGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 2, // Add this line
                        ),
                        child: loading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                'Sign Up',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Login Link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Already have an account? '),
                        InkWell(
                          onTap: () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoginPage(),
                            ),
                          ),
                          child: const Text(
                            'Login',
                            style: TextStyle(
                              color: _darkGreen,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 50),
                  ],
                ),
              ),
            ),
          ),
          // App Logo over the background
          Positioned(
            top: MediaQuery.of(context).padding.top + 30, // Position it nicely
            left: 0,
            right: 0,
            child: const Center(
              child: Icon(
                Icons.filter_vintage,
                size: 40,
                color: Colors.white,
              ), // Using a plant-like icon
            ),
          ),
        ],
      ),
    );
  }
}
