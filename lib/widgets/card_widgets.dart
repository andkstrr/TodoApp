import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TaskCountCard extends StatelessWidget {
  final String title;
  final int count;
  final Color color;

  const TaskCountCard({
    super.key,
    required this.title,
    required this.color,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.work_outline, color: color, size: 22),

          const SizedBox(height: 12),
          Text(
            count.toString(),
            style: GoogleFonts.onest(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            title,
            style: GoogleFonts.onest(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}
