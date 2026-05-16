import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'dart:math' as math;
import '../services/storage_service.dart';

class FlashcardScreen extends StatefulWidget {
  const FlashcardScreen({super.key});

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> with TickerProviderStateMixin {
  List<Map<String, String>> _cards = [];
  int _currentIndex = 0;
  bool _showAnswer = false;
  bool _isLoading = true;
  late AnimationController _flipController;
  late Animation<double> _flipAnimation;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _flipAnimation = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _flipController, curve: Curves.easeInOut));
    _loadCards();
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  Future<void> _loadCards() async {
    final cards = await StorageService.getFlashcards();
    if (mounted) setState(() { _cards = cards; _isLoading = false; });
  }

  void _flip() {
    if (_showAnswer) { _flipController.reverse(); } else { _flipController.forward(); }
    setState(() => _showAnswer = !_showAnswer);
  }

  void _next() {
    _flipController.reset();
    setState(() { _currentIndex = (_currentIndex + 1) % _cards.length; _showAnswer = false; });
  }

  void _prev() {
    _flipController.reset();
    setState(() { _currentIndex = (_currentIndex - 1 + _cards.length) % _cards.length; _showAnswer = false; });
  }

  void _showAddCard() {
    final qCtrl = TextEditingController();
    final aCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom + 24, top: 24, left: 24, right: 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 20),
          const Text('Add Flashcard', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 16),
          TextField(controller: qCtrl, decoration: InputDecoration(labelText: 'Question', filled: true, fillColor: Colors.grey.shade50, border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none))),
          const SizedBox(height: 12),
          TextField(controller: aCtrl, decoration: InputDecoration(labelText: 'Answer', filled: true, fillColor: Colors.grey.shade50, border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none))),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                if (qCtrl.text.trim().isNotEmpty && aCtrl.text.trim().isNotEmpty) {
                  final updated = [..._cards, {'question': qCtrl.text.trim(), 'answer': aCtrl.text.trim()}];
                  await StorageService.saveFlashcards(updated);
                  if (mounted) setState(() => _cards = updated);
                  if (mounted) Navigator.pop(ctx);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6366F1), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), elevation: 0),
              child: const Text('Add Card', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0,
        leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(LucideIcons.arrowLeft, color: Color(0xFF1E293B))),
        title: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('YFlashcards', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 22, color: Color(0xFF1E293B))),
          Text('STUDY QUICKLY', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.grey, letterSpacing: 2)),
        ]),
        actions: [IconButton(onPressed: _showAddCard, icon: const Icon(LucideIcons.plus, color: Color(0xFF6366F1)))],
      ),
      body: _cards.isEmpty
          ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(LucideIcons.layers, size: 52, color: Colors.grey.shade200),
              const SizedBox(height: 12),
              const Text('No flashcards yet', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.grey)),
              const SizedBox(height: 8),
              ElevatedButton(onPressed: _showAddCard, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6366F1), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))), child: const Text('Add First Card')),
            ]))
          : Padding(
              padding: const EdgeInsets.all(24),
              child: Column(children: [
                Text('${_currentIndex + 1} of ${_cards.length}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.grey.shade400)),
                const SizedBox(height: 20),
                Expanded(
                  child: GestureDetector(
                    onTap: _flip,
                    child: AnimatedBuilder(
                      animation: _flipAnimation,
                      builder: (ctx, _) {
                        final angle = _flipAnimation.value * math.pi;
                        final showFront = _flipAnimation.value < 0.5;
                        return Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()..setEntry(3, 2, 0.001)..rotateY(angle),
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft, end: Alignment.bottomRight,
                                colors: showFront ? [const Color(0xFF1E293B), const Color(0xFF334155)] : [const Color(0xFF6366F1), const Color(0xFF818CF8)],
                              ),
                              borderRadius: BorderRadius.circular(32),
                              boxShadow: [BoxShadow(color: (showFront ? Colors.blueGrey : const Color(0xFF6366F1)).withOpacity(0.25), blurRadius: 32, offset: const Offset(0, 12))],
                            ),
                            child: Transform(
                              alignment: Alignment.center,
                              transform: Matrix4.identity()..rotateY(showFront ? 0 : math.pi),
                              child: Padding(
                                padding: const EdgeInsets.all(36),
                                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                                  Text(showFront ? 'QUESTION' : 'ANSWER', style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 2)),
                                  const SizedBox(height: 20),
                                  Text(showFront ? _cards[_currentIndex]['question']! : _cards[_currentIndex]['answer']!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, height: 1.4)),
                                  const SizedBox(height: 24),
                                  Text('Tap to flip', style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 12, fontWeight: FontWeight.w600)),
                                ]),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(onPressed: _prev, style: IconButton.styleFrom(backgroundColor: Colors.grey.shade100, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))), icon: const Icon(LucideIcons.chevronLeft)),
                    Row(children: List.generate(math.min(_cards.length, 5), (i) => AnimatedContainer(duration: const Duration(milliseconds: 250), margin: const EdgeInsets.symmetric(horizontal: 3), width: i == _currentIndex % 5 ? 20 : 8, height: 8, decoration: BoxDecoration(color: i == _currentIndex % 5 ? const Color(0xFF6366F1) : Colors.grey.shade200, borderRadius: BorderRadius.circular(4))))),
                    IconButton(onPressed: _next, style: IconButton.styleFrom(backgroundColor: const Color(0xFF6366F1), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))), icon: const Icon(LucideIcons.chevronRight, color: Colors.white)),
                  ],
                ),
              ]),
            ),
    );
  }
}
