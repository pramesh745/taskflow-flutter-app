import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/features/dashboard/widgets/stats_card.dart';
import 'package:taskflow/features/dashboard/widgets/task_list_item.dart';
import 'package:taskflow/features/tasks/screens/add_task_screen.dart';
import 'package:taskflow/providers/auth_provider.dart';
import 'package:taskflow/providers/task_provider.dart';
import 'package:taskflow/models/task_model.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late TaskProvider _taskProvider;

  @override
  void initState() {
    super.initState();

    _taskProvider = context.read<TaskProvider>();
    Future.microtask(() {
      _taskProvider.listenToTasks();
    });
  }

  @override
  void dispose(){
    _taskProvider.stopListeningToTasks();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      appBar: AppBar(
        title: const Text(
          'TaskFlow',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,

        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Logout",
            onPressed: () async {
              try {
                await context.read<AuthProvider>().logout();
              } catch (e) {
                if (!context.mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Unable to logout. Please try again."),
                  ),
                );
              }
            },
          ),
        ],
      ),

      body: taskProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : taskProvider.errorMessage != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(taskProvider.errorMessage!),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      context.read<TaskProvider>().listenToTasks();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Welcome back!',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 6),

                    const Text(
                      "Here's what's happening with your tasks today.",
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),

                    const SizedBox(height: 25),

                    GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: 1.3,

                      children: [
                        StatsCard(
                          title: "Total Tasks",
                          value: taskProvider.totalTasks,
                          icon: Icons.task_alt,
                          color: Colors.blue,
                        ),

                        StatsCard(
                          title: "Completed",
                          value: taskProvider.completedTasks,
                          icon: Icons.check_circle_outline,
                          color: Colors.green,
                        ),

                        StatsCard(
                          title: "Pending",
                          value: taskProvider.pendingTasks,
                          icon: Icons.pending_actions,
                          color: Colors.orange,
                        ),

                        StatsCard(
                          title: "In Progress",
                          value: taskProvider.inProgressTasks,
                          icon: Icons.timelapse,
                          color: Colors.purple,
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          TextField(
                            onChanged: (value) {
                              context.read<TaskProvider>().updateSearchQuery(
                                value,
                              );
                            },
                            decoration: InputDecoration(
                              hintText: "Search Tasks...",
                              prefixIcon: Icon(Icons.search),
                              suffixIcon: PopupMenuButton<TaskSortOption>(
                                icon: const Icon(Icons.sort),
                                tooltip: "Sort tasks",
                                onSelected: (option) {
                                  context.read<TaskProvider>().updateSortOption(
                                    option,
                                  );
                                },
                                itemBuilder: (context) => [
                                  const PopupMenuItem(
                                    value: TaskSortOption.priority,
                                    child: Text("Priority: High to Low"),
                                  ),
                                  const PopupMenuItem(
                                    value: TaskSortOption.dueDateAscending,
                                    child: Text("Due Date: Earliest First"),
                                  ),
                                  const PopupMenuItem(
                                    value: TaskSortOption.dueDateDescending,
                                    child: Text("Due Date: Latest First"),
                                  ),
                                ],
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),

                          const SizedBox(height: 15),

                          DropdownButtonFormField<TaskStatus?>(
                            initialValue: null,
                            decoration: InputDecoration(
                              labelText: "Filter by Status",
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            items: [
                              const DropdownMenuItem<TaskStatus?>(
                                value: null,
                                child: Text("All Tasks"),
                              ),
                              ...TaskStatus.values.map((status) {
                                return DropdownMenuItem(
                                  value: status,
                                  child: Text(
                                    status == TaskStatus.inProgress
                                        ? "In Progress"
                                        : status.name[0].toUpperCase() +
                                              status.name.substring(1),
                                  ),
                                );
                              }),
                            ],
                            onChanged: (status) {
                              context.read<TaskProvider>().updateStatusFilter(
                                status,
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    "Overall Progress",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Colors.green,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      "${(taskProvider.completionPercentage * 100).toStringAsFixed(1)}% Completed",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 15),

                              LinearProgressIndicator(
                                value: taskProvider.completionPercentage,
                                minHeight: 10,
                                borderRadius: BorderRadius.circular(10),
                                backgroundColor: Colors.grey.shade200,
                                color: Colors.blue,
                              ),

                              const SizedBox(height: 10),

                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "${taskProvider.completedTasks} of ${taskProvider.totalTasks} tasks completed",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),

                                  Text(
                                    "Keep it up!",
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.green,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 25),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "My Tasks",
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.grey.withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                "${taskProvider.sortedTasks.length} Tasks",
                                style: TextStyle(
                                  color: Colors.blueAccent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 15),

                        if (taskProvider.sortedTasks.isEmpty)
                          SizedBox(
                            height: 250,
                            width: double.infinity,
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.inbox_outlined,
                                  size: 55,
                                  color: Colors.grey,
                                ),
                                SizedBox(height: 12),
                                Text("No matching tasks found"),
                                Text("Try changing your search or filter"),
                              ],
                            ),
                          )
                        else
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: taskProvider.sortedTasks.length,
                            itemBuilder: (context, index) {
                              final task = taskProvider.sortedTasks[index];

                              return TaskListItem(task: task);
                            },
                          ),
                        const SizedBox(height: 25),
                      ],
                    ),
                  ],
                ),
              ),
            ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddTaskScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
