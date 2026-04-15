import 'package:flutter/material.dart';

class CheckoutPage extends StatelessWidget {
  final Map<String, dynamic> product;
  final Color primaryColor = const Color(0xFF059669);

  const CheckoutPage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    int price = product['pPrice'] ?? 0;
    int delivery = 40;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: const Text("Checkout", style: TextStyle(color: Colors.white)),
        backgroundColor: primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 1. Delivery Address Section
            _buildSection(
              title: "Delivery Address",
              child: const Column(
                children: [
                  TextField(decoration: InputDecoration(hintText: "Full Name")),
                  SizedBox(height: 10),
                  TextField(
                    decoration: InputDecoration(hintText: "Phone Number"),
                  ),
                  SizedBox(height: 10),
                  TextField(
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: "Complete Address (Village/City, Pin Code)",
                    ),
                  ),
                ],
              ),
            ),

            // 2. Order Summary Section
            _buildSection(
              title: "Order Summary",
              child: Row(
                children: [
                  Container(
                    height: 60,
                    width: 60,
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: product['imageUrl'] != null
                        ? Image.network(product['imageUrl'], fit: BoxFit.cover)
                        : const Icon(Icons.agriculture),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      product['pName'] ?? "Product",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Text(
                    "₹$price",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),

            // 3. Price Details
            _buildSection(
              title: "Price Details",
              child: Column(
                children: [
                  _priceRow("Price", "₹$price"),
                  _priceRow("Delivery Charges", "₹$delivery"),
                  const Divider(),
                  _priceRow(
                    "Total Amount",
                    "₹${price + delivery}",
                    isBold: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildPaymentBar(context, price + delivery),
    );
  }

  Widget _buildSection({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(top: 8),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _priceRow(String label, String val, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            val,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentBar(BuildContext context, int total) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.black12)),
      ),
      child: Row(
        children: [
          Text(
            "₹$total",
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
            ),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Order Placed Successfully!")),
              );
              Navigator.popUntil(context, (route) => route.isFirst);
            },
            child: const Text(
              "Confirm Order",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
