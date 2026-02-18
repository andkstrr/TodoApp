import 'package:flutter/material.dart';

class DetailSkeleton extends StatelessWidget {
  const DetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text("Dummy"), 
          ),
          const SizedBox(height: 16),

          // Dummy Title
          const Text(
            "This is a dummy title for skeleton loading",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),

          // Dummy Row
          Row(
            children: [
              const Icon(Icons.flag, size: 16),
              const SizedBox(width: 4),
              const Text("HIGH PRIORITY"),
              const SizedBox(width: 16),
              const Icon(Icons.calendar_today, size: 16),
              const SizedBox(width: 4),
              const Text("2026-12-30"),
            ],
          ),
          const Divider(height: 40),

          // Dummy Description
          const Text(
            "Description",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          const Text(
            "This is a long dummy description to fill the skeleton space. It should span multiple lines so the shimmer looks natural and realistic.",
            style: TextStyle(height: 1.5),
          ),
          const SizedBox(height: 24),

          // Dummy Assigned To
          const Text(
            "Assigned To",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              CircleAvatar(backgroundColor: Colors.grey.shade200),
              const SizedBox(width: 12),
              const Text("Dummy Assignee Name"),
            ],
          ),
        ],
      ),
    );
  }
}
