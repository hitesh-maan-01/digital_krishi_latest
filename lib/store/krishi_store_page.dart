// ignore_for_file: library_private_types_in_public_api, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'Cart_page.dart';
import 'Product_detail_page.dart';
import 'seller_upload_page.dart';
import 'seller_products_page.dart';
import 'checkout_page.dart';

class KrishiStorePage extends StatefulWidget {
  const KrishiStorePage({super.key});

  @override
  _KrishiStorePageState createState() => _KrishiStorePageState();
}

class _KrishiStorePageState extends State<KrishiStorePage> {
  final Color primaryColor = const Color(0xFF059669); // Emerald Green
  List<Map<String, dynamic>> cartItems = [];
  TextEditingController searchController = TextEditingController();
  String searchQuery = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        backgroundColor: primaryColor,
        elevation: 0,
        title: const Text(
          "Krishi Store",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.inventory_2_outlined, color: Colors.white),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const SellerProductsPage(),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add_business, color: Colors.white),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SellerUploadPage()),
            ),
          ),
          _buildCartIcon(),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(70),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: TextField(
              controller: searchController,
              onChanged: (value) {
                setState(() {
                  searchQuery = value
                      .toLowerCase(); // Search ko lowercase karein taaki matching asan ho
                });
              },
              decoration: InputDecoration(
                hintText: "Search seeds, tools, fertilizers...",
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                // Clear button add karein jab user kuch type kare
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.grey),
                        onPressed: () {
                          searchController.clear();
                          setState(() {
                            searchQuery = "";
                          });
                        },
                      )
                    : null,
                fillColor: Colors.white,
                filled: true,
                contentPadding: EdgeInsets.zero,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('products')
            .where('isVerified', isEqualTo: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          var allDocs = snapshot.data!.docs;

          var filteredDocs = allDocs.where((doc) {
            var data = doc.data() as Map<String, dynamic>;
            String name = (data['pName'] ?? "").toLowerCase();
            String category = (data['pCategory'] ?? "").toLowerCase();

            return name.contains(searchQuery) || category.contains(searchQuery);
          }).toList();

          if (filteredDocs.isEmpty) {
            return const Center(child: Text("No matching products found."));
          }

          return ListView.builder(
            itemCount: filteredDocs.length,
            padding: const EdgeInsets.only(top: 4),
            itemBuilder: (context, index) {
              var data = filteredDocs[index].data() as Map<String, dynamic>;
              return _buildProductCard(data);
            },
          );
        },
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    bool isRental = product['isRental'] ?? false;
    int price = product['pPrice'] ?? 0;
    int oldPrice = product['pOldPrice'] ?? (price + 200);
    int discount = oldPrice > 0
        ? (((oldPrice - price) / oldPrice) * 100).round()
        : 0;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ProductDetailPage(product: product),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        color: Colors.white,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      Container(
                        height: 110,
                        width: 110,
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child:
                            product['imageUrl'] != null &&
                                product['imageUrl'] != ""
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  product['imageUrl'],
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.broken_image),
                                ),
                              )
                            : Icon(
                                isRental ? Icons.agriculture : Icons.grass,
                                color: primaryColor,
                                size: 50,
                              ),
                      ),
                      Positioned(
                        top: 0,
                        left: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: const BoxDecoration(
                            color: Colors.orange,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(8),
                              bottomRight: Radius.circular(8),
                            ),
                          ),
                          child: Text(
                            isRental ? "Lease Deal" : "Best Seller",
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product['pName'] ?? "",
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.star,
                              color: Colors.amber,
                              size: 14,
                            ),
                            Text(
                              " ${product['pRating'] ?? 4.0}",
                              style: const TextStyle(
                                color: Colors.blue,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              " (${product['pReviews'] ?? 0})",
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            const Text(
                              "₹",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              "$price",
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              "₹$oldPrice",
                              style: const TextStyle(
                                color: Colors.grey,
                                decoration: TextDecoration.lineThrough,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              "$discount% OFF",
                              style: const TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        const Text(
                          "Delivery by Tomorrow",
                          style: TextStyle(color: Colors.black54, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(color: Colors.black12, height: 1),
            Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: isRental
                        ? null
                        : () => setState(() => cartItems.add(product)),
                    icon: Icon(
                      Icons.add_shopping_cart,
                      size: 18,
                      color: isRental ? Colors.grey : primaryColor,
                    ),
                    label: Text(
                      isRental ? "Booking Open" : "Add to Cart",
                      style: TextStyle(
                        color: isRental ? Colors.grey : primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Container(height: 25, width: 1, color: Colors.black12),
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CheckoutPage(product: product),
                        ),
                      );
                    },
                    child: const Text(
                      "Buy Now",
                      style: TextStyle(
                        color: Colors.orange,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartIcon() {
    return Stack(
      alignment: Alignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CartPage(cartItems: cartItems),
            ),
          ),
        ),
        if (cartItems.isNotEmpty)
          Positioned(
            right: 5,
            top: 5,
            child: CircleAvatar(
              radius: 8,
              backgroundColor: Colors.orange,
              child: Text(
                '${cartItems.length}',
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
