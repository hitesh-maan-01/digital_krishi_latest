// ignore_for_file: file_names, deprecated_member_use

import 'package:flutter/material.dart';

class ProductDetailPage extends StatelessWidget {
  final Map<String, dynamic> product;
  final Color primaryColor = const Color(0xFF059669);

  const ProductDetailPage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    // Handling real Firebase data keys
    int price = product['pPrice'] ?? 0;
    int oldPrice = product['pOldPrice'] ?? (price + 200);
    bool isRental = product['isRental'] ?? false;
    String? imageUrl = product['imageUrl'];

    int discount = oldPrice > 0
        ? (((oldPrice - price) / oldPrice) * 100).round()
        : 0;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: Colors.black),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.favorite_border, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- IMAGE SECTION ---
                Container(
                  height: 380,
                  width: double.infinity,
                  color: const Color(0xFFF5F5F5),
                  child: Hero(
                    tag: product['pName'] ?? 'product',
                    child: imageUrl != null && imageUrl.isNotEmpty
                        ? Image.network(imageUrl, fit: BoxFit.contain)
                        : Icon(
                            isRental ? Icons.agriculture : Icons.grass,
                            size: 150,
                            color: Colors.grey,
                          ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isRental
                            ? "MACHINE LEASE"
                            : (product['pTag'] ?? "PREMIUM QUALITY"),
                        style: TextStyle(
                          color: primaryColor,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        product['pName'] ?? "Product Name",
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Rating Row
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  "${product['pRating'] ?? 4.0}",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Icon(
                                  Icons.star,
                                  color: Colors.white,
                                  size: 14,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            "${product['pReviews'] ?? 0} Ratings",
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                      const Divider(color: Colors.black12, height: 30),

                      // Pricing Section
                      Row(
                        children: [
                          Text(
                            "-$discount%",
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontSize: 28,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            "₹$price",
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (isRental)
                            Text(
                              " ${product['pUnit'] ?? '/ Day'}",
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.grey,
                              ),
                            ),
                        ],
                      ),
                      Text(
                        "M.R.P.: ₹$oldPrice",
                        style: const TextStyle(
                          color: Colors.grey,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),

                      const SizedBox(height: 24),

                      // --- DESCRIPTION ---
                      const Text(
                        "Description",
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        product['pDesc'] ??
                            "No description available for this product.",
                        style: const TextStyle(
                          color: Colors.black87,
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 24),

                      // --- SPECIFICATIONS TABLE ---
                      const Text(
                        "Specifications",
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildSpecTable(isRental),

                      const SizedBox(height: 120), // Bottom space for bar
                    ],
                  ),
                ),
              ],
            ),
          ),
          _buildBottomBar(isRental),
        ],
      ),
    );
  }

  Widget _buildSpecTable(bool isRental) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          _buildSpecRow("Category", product['pCategory'] ?? "General"),
          if (isRental) ...[
            _buildSpecRow("Fuel Type", "Diesel"),
            _buildSpecRow("Transmission", "Manual"),
            _buildSpecRow("Verification", "Admin Approved"),
          ] else ...[
            _buildSpecRow("Condition", "Brand New"),
            _buildSpecRow("Delivery", "3-5 Business Days"),
            _buildSpecRow("Return Policy", "7 Days Returnable"),
          ],
          _buildSpecRow("Seller", "Krishi Verified Seller", isLast: true),
        ],
      ),
    );
  }

  Widget _buildSpecRow(String title, String value, {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(bool isRental) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(top: BorderSide(color: Colors.black12)),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
          ],
        ),
        child: Row(
          children: [
            if (!isRental) ...[
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: primaryColor),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () {},
                  child: Text(
                    "ADD TO CART",
                    style: TextStyle(
                      color: primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isRental ? primaryColor : Colors.orange,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () {},
                child: Text(
                  isRental ? "BOOK LEASE" : "BUY NOW",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
