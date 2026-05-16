import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../services/storage_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _notesCount = 0;
  int _tasksCount = 0;
  int _doneCount = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final notes = await StorageService.getNotes();
    final tasks = await StorageService.getTasks();
    if (mounted) setState(() {
      _notesCount = notes.length;
      _tasksCount = tasks.length;
      _doneCount = tasks.where((t) => t.completed).length;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 16),
              Container(
                width: 90, height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(colors: [Color(0xFF6366F1), Color(0xFF818CF8)]),
                  boxShadow: [BoxShadow(color: const Color(0xFF6366F1).withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 6))],
                ),
                child: const Icon(LucideIcons.user, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 16),
              const Text('Local User', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF1E293B))),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFF6366F1).withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                child: const Text('OFFLINE · PRIVACY FIRST', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Color(0xFF6366F1), letterSpacing: 1.5)),
              ),
              const SizedBox(height: 32),
              // Stats
              Row(children: [
                _buildStat('$_notesCount', 'Notes', LucideIcons.stickyNote, const Color(0xFF6366F1)),
                const SizedBox(width: 12),
                _buildStat('$_tasksCount', 'Tasks', LucideIcons.listChecks, Colors.blueGrey),
                const SizedBox(width: 12),
                _buildStat('$_doneCount', 'Done', LucideIcons.checkCircle2, Colors.green),
              ]),
              const SizedBox(height: 28),
              // Info Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(children: [
                  _buildInfoRow(LucideIcons.shield, 'Privacy', 'Data stays on your device'),
                  const Divider(height: 28),
                  _buildInfoRow(LucideIcons.wifi, 'Mode', 'Fully offline — no internet needed'),
                  const Divider(height: 28),
                  _buildInfoRow(LucideIcons.zap, 'Version', 'v3.0.0-offline'),
                  const Divider(height: 28),
                  _buildInfoRow(LucideIcons.smartphone, 'Build', 'YNotes — Your Notes, Your Rules'),
                ]),
              ),
              const SizedBox(height: 28),
              const Text('Privacy First: Your data never leaves your phone.', textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStat(String value, String label, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(color: color.withOpacity(0.07), borderRadius: BorderRadius.circular(20)),
        child: Column(children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: color)),
          Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.grey.shade500)),
        ]),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(children: [
      Icon(icon, size: 18, color: const Color(0xFF6366F1)),
      const SizedBox(width: 12),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.grey.shade400, letterSpacing: 0.5)),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1E293B))),
      ]),
    ]);
  }
}
