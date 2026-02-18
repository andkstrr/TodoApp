import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:todo_veten/widgets/detail_widgets.dart';
import 'package:todo_veten/widgets/dialog_widgets.dart';
import '../../provider/task_provider.dart';
import 'edit_task.dart';

class DetailTask extends StatefulWidget {
  final int taskId;
  final String title;

  const DetailTask({super.key, required this.taskId, required this.title});

  @override
  State<DetailTask> createState() => _DetailTaskState();
}

class _DetailTaskState extends State<DetailTask> {
  @override
  void initState() {
    super.initState();
    // call api when screen is ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TaskProvider>(context, listen: false).showTask(widget.taskId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.black87,
            size: 16,
          ),
        ),
        title: Text(
          "Detail Task",
          style: GoogleFonts.onest(
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        top: true,
        bottom: true,
        child: Consumer<TaskProvider>(
          builder: (context, provider, child) {
            // loading
            if (provider.isLoading) {
              return const Skeletonizer(child: DetailSkeleton());
            }

            // error
            if (provider.errorMessage.isNotEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 40,
                    ),
                    const SizedBox(height: 8),
                    Text("Failed to fetch: ${provider.errorMessage}"),
                    TextButton(
                      onPressed: () => provider.showTask(widget.taskId),
                      child: const Text("Coba Lagi"),
                    ),
                  ],
                ),
              );
            }

            // null
            if (provider.selectedTask == null) {
              return Center(
                child: Text(
                  "No task data available",
                  style: GoogleFonts.onest(color: Colors.grey),
                ),
              );
            }

            final task = provider.selectedTask!;

            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // status badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(
                              task.status,
                            ).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: _getStatusColor(task.status),
                            ),
                          ),
                          child: Text(
                            task.status.toUpperCase().replaceAll('_', ' '),
                            style: GoogleFonts.onest(
                              color: _getStatusColor(task.status),
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // task title
                        Text(
                          task.title,
                          style: GoogleFonts.onest(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 14),

                        // priority & due date
                        Row(
                          children: [
                            Icon(Icons.flag, size: 16, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Text(
                              "${task.priority.toUpperCase()} Priority",
                              style: GoogleFonts.onest(color: Colors.grey[600]),
                            ),
                            const SizedBox(width: 16),
                            Icon(
                              Icons.calendar_today,
                              size: 16,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              task.dueDate,
                              style: GoogleFonts.onest(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                        const Divider(height: 40),

                        // task description
                        Text(
                          "Description",
                          style: GoogleFonts.onest(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          task.description,
                          style: GoogleFonts.onest(
                            color: Colors.grey[600],
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // assigned to
                        Text(
                          "Assigned To",
                          style: GoogleFonts.onest(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: Colors.blueAccent.withValues(
                                alpha: 0.1,
                              ),
                              child: Text(
                                task.assignedTo.isNotEmpty
                                    ? task.assignedTo[0].toUpperCase()
                                    : "?",
                                style: GoogleFonts.onest(
                                  color: Colors.blueAccent,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Flexible(
                              child: Text(
                                task.assignedTo,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.onest(
                                  fontSize: 16,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // action button
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => showDialog(
                            context: context,
                            builder: (context) =>
                                DeleteTaskDialog(taskId: task.id!),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: const BorderSide(color: Color(0xFFE0E0E0)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            "Delete Task",
                            style: GoogleFonts.onest(
                              color: Colors.black,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),

                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const EditTask(),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blueAccent,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            "Edit Task",
                            style: GoogleFonts.onest(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // color status
  Color _getStatusColor(String status) {
    switch (status) {
      case 'done':
        return Colors.green;
      case 'in_progress':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}
