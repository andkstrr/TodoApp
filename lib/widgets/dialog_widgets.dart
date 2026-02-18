import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:todo_veten/provider/task_provider.dart';

class DeleteTaskDialog extends StatefulWidget {
  final int taskId;
  const DeleteTaskDialog({super.key, required this.taskId});

  @override
  State<DeleteTaskDialog> createState() => _DeleteTaskDialogState();
}

class _DeleteTaskDialogState extends State<DeleteTaskDialog> {
  bool _isDeleting = false;

  Future<void> _deleteTask() async {
    setState(() {
      _isDeleting = true;
    });

    try {
      await Provider.of<TaskProvider>(
        context,
        listen: false,
      ).deleteTask(widget.taskId);

      if (mounted) {
        Navigator.pop(context); // dialog
        Navigator.pop(context); // home screen

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Task deleted successfully",
              style: GoogleFonts.onest(),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isDeleting = false);
        Navigator.pop(context);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed to delete: $e", style: GoogleFonts.onest()),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: Text(
        "Delete Task",
        style: GoogleFonts.onest(
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
      content: Text(
        "Are you sure you want to delete this task? This action cannot be undone.",
        style: GoogleFonts.onest(color: Colors.grey[700], fontSize: 14),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      actions: [
        // cancel button
        TextButton(
          onPressed: _isDeleting ? null : () => Navigator.pop(context, false),
          child: Text("Cancel", style: GoogleFonts.onest(color: Colors.grey)),
        ),

        // delete button
        TextButton(
          onPressed: _isDeleting ? null : _deleteTask,
          child: _isDeleting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.red,
                  ),
                )
              : Text(
                  "Delete",
                  style: GoogleFonts.onest(
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ],
    );
  }
}
