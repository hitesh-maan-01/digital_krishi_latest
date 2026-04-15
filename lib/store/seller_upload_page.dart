// ignore_for_file: library_private_types_in_public_api, use_build_context_synchronously

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class SellerUploadPage extends StatefulWidget {
  const SellerUploadPage({super.key});

  @override
  _SellerUploadPageState createState() => _SellerUploadPageState();
}

class _SellerUploadPageState extends State<SellerUploadPage> {
  final _formKey = GlobalKey<FormState>();
  final Color primaryColor = const Color(0xFF059669);

  // Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController oldPriceController = TextEditingController();
  final TextEditingController descController = TextEditingController();

  // State Variables
  bool isRental = false;
  String selectedCategory = "Seeds";
  File? _selectedImage;
  bool _isLoading = false;

  final List<String> categories = [
    "Seeds",
    "Fertilizers",
    "Pesticides",
    "Tools",
    "Organic",
    "Machinery",
  ];

  // Function to pick image from gallery
  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  Future<void> _submitToFirebase() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        String imageUrl = ""; // Default empty if no image is selected

        // 1. Upload Image to Firebase Storage ONLY if an image is selected
        if (_selectedImage != null) {
          String fileName = 'prod_${DateTime.now().millisecondsSinceEpoch}.jpg';
          Reference ref = FirebaseStorage.instance.ref().child(
            'products/$fileName',
          );
          await ref.putFile(_selectedImage!);
          imageUrl = await ref.getDownloadURL();
        }

        // 2. Add to Firestore
        await FirebaseFirestore.instance.collection('products').add({
          'pName': nameController.text,
          'pPrice': int.parse(priceController.text),
          'pOldPrice': int.parse(oldPriceController.text),
          'pDesc': descController.text,
          'pCategory': selectedCategory,
          'isRental': isRental,
          'pUnit': isRental ? "/ Day" : "",
          'isVerified': false,
          'sellerId': "user_1",
          'imageUrl': imageUrl, // Will be empty string if image was optional
          'createdAt': FieldValue.serverTimestamp(),
          'pRating': 4.5,
          'pReviews': 0,
          'delivery': "3-5 Days",
          'pTag': isRental ? "Lease" : "New Arrival",
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Submitted! Waiting for Admin Approval."),
          ),
        );
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}")));
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Sell/Lease Product",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: primaryColor))
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // 1. IMAGE PICKER SECTION
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Product Photo",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        "(Optional)",
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      height: 180,
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: _selectedImage == null
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_a_photo,
                                  size: 40,
                                  color: primaryColor.withOpacity(0.6),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  "Tap to select image",
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ],
                            )
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(
                                _selectedImage!,
                                fit: BoxFit.cover,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 2. TEXT INPUTS
                  _buildInput(
                    nameController,
                    "Product/Machine Name",
                    hint: "e.g. Mahindra Arjun 555",
                  ),

                  // 3. CATEGORY DROPDOWN
                  const Text(
                    "Category",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade400),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedCategory,
                        isExpanded: true,
                        items: categories.map((String category) {
                          return DropdownMenuItem(
                            value: category,
                            child: Text(category),
                          );
                        }).toList(),
                        onChanged: (val) =>
                            setState(() => selectedCategory = val!),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  _buildInput(
                    priceController,
                    "Your Price (₹)",
                    isNumber: true,
                    hint: "Enter selling/rent price",
                  ),
                  _buildInput(
                    oldPriceController,
                    "Market Price / MRP (₹)",
                    isNumber: true,
                    hint: "Original price for discount",
                  ),
                  _buildInput(
                    descController,
                    "Full Description",
                    maxLines: 4,
                    hint: "Mention condition, age, or usage details",
                  ),

                  // 4. RENTAL SWITCH
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeColor: primaryColor,
                    title: const Text(
                      "Is this for Lease/Rent?",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text(
                      "Enable this for machinery like Tractors",
                    ),
                    value: isRental,
                    onChanged: (val) => setState(() => isRental = val),
                  ),

                  const SizedBox(height: 30),

                  // 5. SUBMIT BUTTON
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      padding: const EdgeInsets.all(15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: _submitToFirebase,
                    child: const Text(
                      "SUBMIT FOR VERIFICATION",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }

  Widget _buildInput(
    TextEditingController controller,
    String label, {
    bool isNumber = false,
    int maxLines = 1,
    String? hint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            maxLines: maxLines,
            keyboardType: isNumber ? TextInputType.number : TextInputType.text,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
            ),
            validator: (value) =>
                value!.isEmpty ? "This field is required" : null,
          ),
        ],
      ),
    );
  }
}
