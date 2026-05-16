import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class ResourcesScreen extends StatelessWidget {
  const ResourcesScreen({super.key});

  static const List<Map<String, dynamic>> _resources = [
    {'title': 'Khan Academy', 'desc': 'Free world-class education', 'icon': LucideIcons.graduationCap, 'color': Color(0xFF6366F1), 'tag': 'All Subjects'},
    {'title': 'Coursera', 'desc': 'Online courses from top universities', 'icon': LucideIcons.bookOpen, 'color': Color(0xFF10B981), 'tag': 'Courses'},
    {'title': 'YouTube EDU', 'desc': 'Video lessons on any topic', 'icon': LucideIcons.video, 'color': Color(0xFFEF4444), 'tag': 'Videos'},
    {'title': 'Wolfram Alpha', 'desc': 'Computational knowledge engine', 'icon': LucideIcons.calculator, 'color': Color(0xFFF59E0B), 'tag': 'Math'},
    {'title': 'Google Scholar', 'desc': 'Academic papers and research', 'icon': LucideIcons.search, 'color': Color(0xFF3B82F6), 'tag': 'Research'},
    {'title': 'Project Gutenberg', 'desc': 'Free classic literature', 'icon': LucideIcons.bookMarked, 'color': Color(0xFF8B5CF6), 'tag': 'Books'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0,
        leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(LucideIcons.arrowLeft, color: Color(0xFF1E293B))),
        title: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Resources', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 22, color: Color(0xFF1E293B))),
          Text('LEARNING MATERIALS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.grey, letterSpacing: 2)),
        ]),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: _resources.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (ctx, i) {
          final r = _resources[i];
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.shade100),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 3))],
            ),
            child: Row(children: [
              Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: (r['color'] as Color).withOpacity(0.1), borderRadius: BorderRadius.circular(16)), child: Icon(r['icon'] as IconData, color: r['color'] as Color, size: 24)),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(r['title'] as String, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF1E293B))),
                const SizedBox(height: 3),
                Text(r['desc'] as String, style: TextStyle(color: Colors.grey.shade500, fontSize: 13, fontWeight: FontWeight.w500)),
              ])),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: (r['color'] as Color).withOpacity(0.08), borderRadius: BorderRadius.circular(8)),
                child: Text(r['tag'] as String, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: r['color'] as Color)),
              ),
            ]),
          );
        },
      ),
    );
  }
}
