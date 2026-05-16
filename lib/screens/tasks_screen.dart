import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/task.dart';
import '../services/storage_service.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _taskController = TextEditingController();
  List<Task> _tasks = [];
  bool _isLoading = true;
  String _selectedPriority = 'medium';
  DateTime? _selectedReminder;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadTasks();
  }

  @override
  void dispose() {
    _taskController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadTasks() async {
    final tasks = await StorageService.getTasks();
    if (mounted) setState(() { _tasks = tasks; _isLoading = false; });
  }

  Future<void> _addTask() async {
    if (_taskController.text.trim().isEmpty) return;
    final newTask = Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: 'local_user',
      title: _taskController.text.trim(),
      completed: false,
      priority: _selectedPriority,
      createdAt: DateTime.now(),
      reminderAt: _selectedReminder,
    );
    final updated = [newTask, ..._tasks];
    await StorageService.saveTasks(updated);
    _taskController.clear();
    if (mounted) setState(() { _tasks = updated; _selectedPriority = 'medium'; _selectedReminder = null; });
  }

  Future<void> _toggleTask(Task task) async {
    final updated = _tasks.map((t) => t.id == task.id ? t.copyWith(completed: !t.completed) : t).toList();
    await StorageService.saveTasks(updated);
    if (mounted) setState(() => _tasks = updated);
  }

  Future<void> _deleteTask(String id) async {
    final updated = _tasks.where((t) => t.id != id).toList();
    await StorageService.saveTasks(updated);
    if (mounted) setState(() => _tasks = updated);
  }

  void _showAddTaskSheet() {
    _taskController.clear();
    _selectedPriority = 'medium';
    _selectedReminder = null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (ctx, setSheet) => Container(
          decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 24, top: 24, left: 24, right: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 20),
              const Text('New Task', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF1E293B))),
              const SizedBox(height: 16),
              TextField(
                controller: _taskController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: "What needs to be done?",
                  hintStyle: TextStyle(color: Colors.grey.shade400),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.all(16),
                ),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              const Text('PRIORITY', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.5)),
              const SizedBox(height: 8),
              Row(
                children: ['low', 'medium', 'high'].map((p) {
                  final colors = {'low': Colors.green, 'medium': Colors.amber, 'high': Colors.red};
                  final isSelected = _selectedPriority == p;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setSheet(() => _selectedPriority = p),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? colors[p]!.withOpacity(0.15) : Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: isSelected ? colors[p]! : Colors.transparent, width: 1.5),
                        ),
                        child: Row(children: [
                          Container(width: 8, height: 8, decoration: BoxDecoration(color: isSelected ? colors[p] : Colors.grey.shade300, shape: BoxShape.circle)),
                          const SizedBox(width: 6),
                          Text(p.toUpperCase(), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: isSelected ? colors[p] : Colors.grey)),
                        ]),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  GestureDetector(
                    onTap: () async {
                      final date = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365)));
                      if (date != null && mounted) {
                        final time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
                        if (time != null) setSheet(() => _selectedReminder = DateTime(date.year, date.month, date.day, time.hour, time.minute));
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: _selectedReminder != null ? const Color(0xFF6366F1).withOpacity(0.08) : Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _selectedReminder != null ? const Color(0xFF6366F1) : Colors.transparent),
                      ),
                      child: Row(children: [
                        Icon(LucideIcons.bell, size: 16, color: _selectedReminder != null ? const Color(0xFF6366F1) : Colors.grey),
                        const SizedBox(width: 6),
                        Text(
                          _selectedReminder != null ? '${_selectedReminder!.hour}:${_selectedReminder!.minute.toString().padLeft(2, '0')}' : 'Reminder',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: _selectedReminder != null ? const Color(0xFF6366F1) : Colors.grey),
                        ),
                      ]),
                    ),
                  ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: () { _addTask(); Navigator.pop(context); },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6366F1),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: const Text('Add Task', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pending = _tasks.where((t) => !t.completed).toList();
    final done = _tasks.where((t) => t.completed).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('YTasks', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: -1, fontSize: 28, color: Color(0xFF1E293B))),
                    Text('${pending.length} pending · ${done.length} done', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.grey.shade400)),
                  ]),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: Colors.blueGrey.shade900.withOpacity(0.08), borderRadius: BorderRadius.circular(14)),
                    child: Icon(LucideIcons.checkSquare, color: Colors.blueGrey.shade900, size: 22),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(16)),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8)]),
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelColor: const Color(0xFF1E293B),
                  unselectedLabelColor: Colors.grey,
                  labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                  tabs: [Tab(text: 'Pending (${pending.length})'), Tab(text: 'Done (${done.length})')],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFF6366F1)))
                  : TabBarView(
                      controller: _tabController,
                      children: [
                        _buildTaskList(pending, emptyMsg: 'No pending tasks 🎉'),
                        _buildTaskList(done, emptyMsg: 'No completed tasks yet'),
                      ],
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.large(
        onPressed: _showAddTaskSheet,
        backgroundColor: Colors.blueGrey.shade900,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: const Icon(LucideIcons.plus, size: 30),
      ),
    );
  }

  Widget _buildTaskList(List<Task> tasks, {required String emptyMsg}) {
    if (tasks.isEmpty) {
      return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(LucideIcons.checkCircle2, size: 52, color: Colors.grey.shade200),
        const SizedBox(height: 12),
        Text(emptyMsg, style: TextStyle(color: Colors.grey.shade400, fontWeight: FontWeight.w600)),
      ]));
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
      itemCount: tasks.length,
      itemBuilder: (ctx, i) => _buildTaskCard(tasks[i]),
    );
  }

  Widget _buildTaskCard(Task task) {
    final priorityColors = {'low': Colors.green, 'medium': Colors.amber, 'high': Colors.red};
    final color = priorityColors[task.priority] ?? Colors.grey;

    return Dismissible(
      key: Key(task.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _deleteTask(task.id),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(20)),
        child: const Icon(LucideIcons.trash2, color: Colors.red),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: task.completed ? Colors.grey.shade50 : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: task.completed ? Colors.transparent : Colors.grey.shade100),
          boxShadow: task.completed ? [] : [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 3))],
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          leading: GestureDetector(
            onTap: () => _toggleTask(task),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 26, height: 26,
              decoration: BoxDecoration(
                color: task.completed ? const Color(0xFF6366F1) : Colors.transparent,
                border: Border.all(color: task.completed ? const Color(0xFF6366F1) : Colors.grey.shade300, width: 2),
                shape: BoxShape.circle,
              ),
              child: task.completed ? const Icon(Icons.check, color: Colors.white, size: 14) : null,
            ),
          ),
          title: Text(task.title, style: TextStyle(
            fontWeight: FontWeight.w700, fontSize: 15,
            color: task.completed ? Colors.grey.shade400 : const Color(0xFF1E293B),
            decoration: task.completed ? TextDecoration.lineThrough : null,
          )),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(children: [
              Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 5),
              Text(task.priority.toUpperCase(), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.grey.shade400, letterSpacing: 0.8)),
              if (task.reminderAt != null) ...[
                const SizedBox(width: 10),
                const Icon(LucideIcons.bell, size: 10, color: Color(0xFF6366F1)),
                const SizedBox(width: 3),
                Text('${task.reminderAt!.hour}:${task.reminderAt!.minute.toString().padLeft(2, '0')}',
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF6366F1))),
              ],
            ]),
          ),
          trailing: GestureDetector(
            onTap: () => _deleteTask(task.id),
            child: Icon(LucideIcons.trash2, size: 16, color: Colors.grey.shade300),
          ),
        ),
      ),
    );
  }
}
