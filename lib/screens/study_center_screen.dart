import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'flashcard_screen.dart';
import 'resources_screen.dart';

class StudyCenterScreen extends StatelessWidget {
  const StudyCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('YStudy', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: -1, fontSize: 28, color: Color(0xFF1E293B))),
                    Text('ACADEMIC TOOLKIT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.grey, letterSpacing: 1.5)),
                  ]),
                  Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(14)),
                    child: const Icon(LucideIcons.bookOpen, color: Colors.green, size: 22)),
                ],
              ),
              const SizedBox(height: 32),
              // Stats Row
              Row(children: [
                _buildStatCard('Flashcards', '5', LucideIcons.layers, const Color(0xFF6366F1)),
                const SizedBox(width: 12),
                _buildStatCard('Resources', '6', LucideIcons.link, Colors.green),
              ]),
              const SizedBox(height: 32),
              const Text('TOOLS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.5)),
              const SizedBox(height: 16),
              _buildCard(context, 'Flashcards', 'Quick recall & spaced repetition', LucideIcons.layers, const Color(0xFF6366F1), const FlashcardScreen()),
              const SizedBox(height: 16),
              _buildCard(context, 'Resources', 'Curated learning materials', LucideIcons.search, Colors.green, const ResourcesScreen()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.06),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: color)),
            Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.grey.shade500)),
          ]),
        ]),
      ),
    );
  }

  Widget _buildCard(BuildContext context, String title, String subtitle, IconData icon, Color color, Widget screen) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => screen)),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [BoxShadow(color: color.withOpacity(0.06), blurRadius: 20, offset: const Offset(0, 6))],
        ),
        child: Row(children: [
          Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(18)),
            child: Icon(icon, color: color, size: 26)),
          const SizedBox(width: 20),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF1E293B))),
            const SizedBox(height: 3),
            Text(subtitle, style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.w600, fontSize: 13)),
          ])),
          Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(10)),
            child: Icon(LucideIcons.chevronRight, color: Colors.grey.shade400, size: 18)),
        ]),
      ),
    );
  }
}
