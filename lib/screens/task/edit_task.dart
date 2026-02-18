import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/task_model.dart';
import '../../provider/task_provider.dart';
import '../../widgets/input_widgets.dart';

class EditTask extends StatefulWidget {
  const EditTask({super.key});

  @override
  State<EditTask> createState() => _EditTaskState();
}

class _EditTaskState extends State<EditTask> {
  // controllers
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _assigneeController = TextEditingController();

  // state variables
  DateTime? _selectedDate;
  String _selectedPriority = 'low';
  String _selectedStatus = 'pending';

  final List<String> _priorities = ['low', 'medium', 'high'];
  final Map<String, String> _statusOptions = {
    'pending': 'Pending',
    'in_progress': 'In Progress',
    'done': 'Done',
  };

  @override
  void initState() {
    super.initState();
    // get old value
    final oldData = Provider.of<TaskProvider>(
      context,
      listen: false,
    ).selectedTask;

    if (oldData != null) {
      _titleController.text = oldData.title;
      _descriptionController.text = oldData.description;
      _assigneeController.text = oldData.assignedTo;
      _selectedPriority = oldData.priority.toLowerCase();
      _selectedStatus = oldData.status;
      _selectedDate = DateTime.tryParse(oldData.dueDate);
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: DateTime(now.year + 5),
    );
    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  void _updateTask() async {
    final provider = Provider.of<TaskProvider>(context, listen: false);
    final taskId = provider.selectedTask?.id;

    if (taskId == null) return;

    if (_titleController.text.isEmpty || _selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Title and Date are required")),
      );
      return;
    }

    final updatedData = TaskModel(
      id: taskId,
      title: _titleController.text,
      description: _descriptionController.text,
      status: _selectedStatus,
      priority: _selectedPriority,
      dueDate: DateFormat('yyyy-MM-dd').format(_selectedDate!),
      assignedTo: _assigneeController.text,
    );

    final success = await provider.updateTask(taskId, updatedData);

    if (success && mounted) {
      Navigator.pop(context); // back to detail
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Task updated successfully")),
      );
    }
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
          "Edit Task",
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
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // title
                    InputLabel(label: "Title"),
                    CustomTextField(
                      controller: _titleController,
                      hintText: "Title",
                    ),
                    const SizedBox(height: 16),

                    // description
                    InputLabel(label: "Description"),
                    CustomTextField(
                      controller: _descriptionController,
                      hintText: "Description",
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),

                    // due date
                    InputLabel(label: "Due Date"),
                    CustomDatePickerField(
                      text: _selectedDate == null
                          ? "Select Date"
                          : DateFormat('MM/dd/yyyy').format(_selectedDate!),
                      onTap: _pickDate,
                    ),
                    const SizedBox(height: 16),

                    // status & priority
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              InputLabel(label: "Status"),
                              CustomDropdownField<String>(
                                value: _selectedStatus,
                                hintText: "Status",
                                items: _statusOptions.entries.map((entry) {
                                  return DropdownMenuItem<String>(
                                    value: entry.key,
                                    child: Text(entry.value),
                                  );
                                }).toList(),
                                onChanged: (val) =>
                                    setState(() => _selectedStatus = val!),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              InputLabel(label: "Priority"),
                              CustomDropdownField<String>(
                                value: _selectedPriority,
                                hintText: "Priority",
                                items: _priorities.map((String value) {
                                  return DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(
                                      value[0].toUpperCase() +
                                          value.substring(1),
                                    ),
                                  );
                                }).toList(),
                                onChanged: (val) =>
                                    setState(() => _selectedPriority = val!),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // assignee
                    InputLabel(label: "Assigned To"),
                    CustomTextField(
                      controller: _assigneeController,
                      hintText: "Assignee Name",
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // button
            Padding(
              padding: const EdgeInsets.all(20),
              child: Consumer<TaskProvider>(
                builder: (context, provider, child) {
                  return Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            "Cancel",
                            style: GoogleFonts.onest(color: Colors.black),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: provider.isLoading ? null : _updateTask,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blueAccent,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: provider.isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  "Update Task",
                                  style: GoogleFonts.onest(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
