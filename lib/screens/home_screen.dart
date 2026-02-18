import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:todo_veten/widgets/card_widgets.dart';
import 'package:todo_veten/widgets/list_tile_widgets.dart';
import '../provider/task_provider.dart';
import 'package:todo_veten/screens/task/create_task.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // call api when screen is ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TaskProvider>(context, listen: false).fetchTasks();
      Provider.of<TaskProvider>(context, listen: false).fetchTaskCounts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: RefreshIndicator(
        onRefresh: () async {
          final provider = Provider.of<TaskProvider>(context, listen: false);
          await provider.fetchTasks();
          await provider.fetchTaskCounts();
        },
        child: SafeArea(
          top: true,
          bottom: true,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Have a Great Day!",
                    style: GoogleFonts.onest(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    "Here's a quick look at your day",
                    style: GoogleFonts.onest(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            TimeOfDay.now().format(context),
                            style: GoogleFonts.onest(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            "Wednesday, 18 Feb, 2026",
                            style: GoogleFonts.onest(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      OutlinedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const CreateTask(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
                          ),
                          minimumSize: const Size(0, 0),
                          side: BorderSide(color: Colors.grey.shade300),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        child: Text(
                          "+ Task",
                          style: GoogleFonts.onest(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  Consumer<TaskProvider>(
                    builder: (context, provider, child) {
                      final counts = provider.taskCounts;

                      return GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.4,
                        children: [
                          TaskCountCard(
                            title: "Pending",
                            count: counts['pending']!,
                            color: Colors.orange,
                          ),
                          TaskCountCard(
                            title: "Progress",
                            count: counts['in_progress']!,
                            color: Colors.blue,
                          ),
                          TaskCountCard(
                            title: "Done",
                            count: counts['done']!,
                            color: Colors.green,
                          ),
                          // TaskFilterCard()
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 28),

                  Text(
                    "List Of Tasks",
                    style: GoogleFonts.onest(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),

                  Consumer<TaskProvider>(
                    builder: (context, provider, child) {
                      // loading
                      if (provider.isLoading) {
                        return Skeletonizer(
                          enabled: true,
                          child: ListTileSkeleton(),
                        );
                      }

                      // error
                      if (provider.errorMessage.isNotEmpty) {
                        return Center(
                          child: Column(
                            children: [
                              const Icon(
                                Icons.error_outline,
                                color: Colors.red,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "Failed to fetch tasks: ${provider.errorMessage}",
                              ),
                              TextButton(
                                onPressed: () => provider.fetchTasks(),
                                child: const Text("Coba Lagi"),
                              ),
                            ],
                          ),
                        );
                      }

                      // null
                      if (provider.tasks.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 20),
                            child: Text(
                              "No task available yet",
                              style: GoogleFonts.onest(color: Colors.grey),
                            ),
                          ),
                        );
                      }

                      // success
                      return ListView.separated(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: provider.tasks.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final tasks = provider.tasks;
                          return ListTileTask(task: tasks[index]);
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
