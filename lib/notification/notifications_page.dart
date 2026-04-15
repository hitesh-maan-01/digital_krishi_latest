import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  String? get userId => Supabase.instance.client.auth.currentUser?.id;

  String _labelForDate(String date) {
    final today = DateTime.now();
    final notifDate = DateTime.parse(date);

    if (DateFormat('yyyy-MM-dd').format(today) == date) {
      return "TODAY";
    }

    if (DateFormat(
          'yyyy-MM-dd',
        ).format(today.subtract(const Duration(days: 1))) ==
        date) {
      return "YESTERDAY";
    }

    return DateFormat('dd MMM yyyy').format(notifDate);
  }

  @override
  Widget build(BuildContext context) {
    if (userId == null) {
      return const Scaffold(
        body: Center(child: Text("Please login to view notifications")),
      );
    }

    final baseRef = FirebaseFirestore.instance
        .collection("users")
        .doc(userId)
        .collection("notifications")
        .orderBy(FieldPath.documentId, descending: true);

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 243, 255, 240),
      appBar: AppBar(
        title: const Text(
          "Notifications",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color.fromARGB(255, 5, 150, 105),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          TextButton(
            onPressed: () async {
              final dates = await baseRef.get();

              for (final dateDoc in dates.docs) {
                final items = await dateDoc.reference.collection("items").get();

                for (final item in items.docs) {
                  await item.reference.update({"read": true});
                }
              }
            },
            child: const Text(
              "Mark all read",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: baseRef.snapshots(),
        builder: (context, dateSnap) {
          if (!dateSnap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final dateDocs = dateSnap.data!.docs;

          if (dateDocs.isEmpty) {
            return const Center(child: Text("No notifications yet."));
          }

          return ListView(
            padding: const EdgeInsets.all(12),
            children: dateDocs.map((dateDoc) {
              final dateLabel = _labelForDate(dateDoc.id);

              final itemsRef = dateDoc.reference
                  .collection("items")
                  .orderBy("timestamp", descending: true);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 6,
                    ),
                    child: Text(
                      dateLabel,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ),
                  StreamBuilder<QuerySnapshot>(
                    stream: itemsRef.snapshots(),
                    builder: (context, itemSnap) {
                      if (!itemSnap.hasData) {
                        return const SizedBox();
                      }

                      final items = itemSnap.data!.docs;

                      return Column(
                        children: items.map((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          final read = data["read"] ?? false;
                          final ts = (data["timestamp"] as Timestamp?)
                              ?.toDate();

                          return Dismissible(
                            key: Key(doc.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 16),
                              color: Colors.red,
                              child: const Icon(
                                Icons.delete,
                                color: Colors.white,
                              ),
                            ),
                            onDismissed: (_) => doc.reference.delete(),
                            child: Card(
                              elevation: 2,
                              color: read
                                  ? Colors.white
                                  : const Color(0xffE8F5E9),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Colors.green.shade100,
                                  child: const Icon(
                                    Icons.notifications_active,
                                    color: Colors.green,
                                  ),
                                ),
                                title: Text(
                                  data["message"] ?? "",
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: read
                                        ? FontWeight.normal
                                        : FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  ts != null
                                      ? DateFormat('hh:mm a').format(ts)
                                      : '',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                                trailing: !read
                                    ? const Icon(
                                        Icons.circle,
                                        color: Colors.green,
                                        size: 12,
                                      )
                                    : null,
                                onTap: () =>
                                    doc.reference.update({"read": true}),
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 6),
                ],
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
