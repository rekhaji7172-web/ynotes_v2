import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/note.dart';
import '../services/storage_service.dart';

const Map<String, Color> _noteColors = {
  'white': Colors.white,
  'indigo': Color(0xFFEEF2FF),
  'purple': Color(0xFFF5F3FF),
  'pink': Color(0xFFFDF2F8),
  'green': Color(0xFFF0FDF4),
  'yellow': Color(0xFFFFFBEB),
  'blue': Color(0xFFEFF6FF),
};

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  List<Note> _notes = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedColor = 'white';

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _loadNotes() async {
    final notes = await StorageService.getNotes();
    if (mounted) setState(() { _notes = notes; _isLoading = false; });
  }

  Future<void> _saveNote({Note? existingNote}) async {
    final title = _titleController.text.isEmpty ? 'Untitled' : _titleController.text;
    final content = _contentController.text;

    List<Note> updated;
    if (existingNote == null) {
      final newNote = Note(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: 'local_user',
        title: title,
        content: content,
        color: _selectedColor,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      updated = [newNote, ..._notes];
    } else {
      updated = _notes.map((n) {
        if (n.id == existingNote.id) {
          return n.copyWith(title: title, content: content, color: _selectedColor, updatedAt: DateTime.now());
        }
        return n;
      }).toList();
    }

    await StorageService.saveNotes(updated);
    if (mounted) setState(() => _notes = updated);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _togglePin(Note note) async {
    final updated = _notes.map((n) {
      if (n.id == note.id) return n.copyWith(isPinned: !n.isPinned);
      return n;
    }).toList();
    updated.sort((a, b) {
      if (a.isPinned && !b.isPinned) return -1;
      if (!a.isPinned && b.isPinned) return 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    await StorageService.saveNotes(updated);
    if (mounted) setState(() => _notes = updated);
  }

  Future<void> _deleteNote(Note note) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Delete Note', style: TextStyle(fontWeight: FontWeight.w800)),
        content: const Text('Are you sure you want to delete this note?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      final updated = _notes.where((n) => n.id != note.id).toList();
      await StorageService.saveNotes(updated);
      if (mounted) setState(() => _notes = updated);
    }
  }

  void _showNoteEditor({Note? note}) {
    _selectedColor = note?.color ?? 'white';
    _titleController.text = note?.title ?? '';
    _contentController.text = note?.content ?? '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (ctx, setSheet) => Container(
          height: MediaQuery.of(context).size.height * 0.88,
          decoration: BoxDecoration(
            color: _noteColors[_selectedColor] ?? Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            top: 24, left: 24, right: 24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('QUICK NOTE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 2)),
                  ElevatedButton(
                    onPressed: () => _saveNote(existingNote: note),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6366F1),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    ),
                    child: const Text('Save', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Color Picker
              SizedBox(
                height: 32,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: _noteColors.entries.map((entry) {
                    final isSelected = _selectedColor == entry.key;
                    return GestureDetector(
                      onTap: () => setSheet(() => _selectedColor = entry.key),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(right: 8),
                        width: isSelected ? 36 : 28,
                        height: isSelected ? 36 : 28,
                        decoration: BoxDecoration(
                          color: entry.key == 'white' ? Colors.white : entry.value,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? const Color(0xFF6366F1) : Colors.grey.shade300,
                            width: isSelected ? 2.5 : 1,
                          ),
                          boxShadow: isSelected ? [BoxShadow(color: const Color(0xFF6366F1).withOpacity(0.3), blurRadius: 6)] : [],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(hintText: 'Title', border: InputBorder.none, hintStyle: TextStyle(color: Colors.grey)),
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Color(0xFF1E293B)),
              ),
              Expanded(
                child: TextField(
                  controller: _contentController,
                  maxLines: null,
                  expands: true,
                  decoration: const InputDecoration(hintText: 'Start typing your thoughts...', border: InputBorder.none, hintStyle: TextStyle(color: Colors.grey)),
                  style: const TextStyle(fontSize: 16, height: 1.7, color: Color(0xFF475569)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pinnedNotes = _notes.where((n) => n.isPinned && (n.title.toLowerCase().contains(_searchQuery.toLowerCase()) || n.content.toLowerCase().contains(_searchQuery.toLowerCase()))).toList();
    final otherNotes = _notes.where((n) => !n.isPinned && (n.title.toLowerCase().contains(_searchQuery.toLowerCase()) || n.content.toLowerCase().contains(_searchQuery.toLowerCase()))).toList();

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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('YNotes', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: -1, fontSize: 28, color: Color(0xFF1E293B))),
                      Text('${_notes.length} notes', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.grey.shade400, letterSpacing: 1)),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: const Color(0xFF6366F1).withOpacity(0.08), borderRadius: BorderRadius.circular(14)),
                    child: const Icon(LucideIcons.stickyNote, color: Color(0xFF6366F1), size: 22),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                onChanged: (val) => setState(() => _searchQuery = val),
                decoration: InputDecoration(
                  prefixIcon: Icon(LucideIcons.search, size: 18, color: Colors.grey.shade400),
                  hintText: 'Search notes...',
                  hintStyle: TextStyle(color: Colors.grey.shade400, fontWeight: FontWeight.w600),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFF6366F1)))
                  : (pinnedNotes.isEmpty && otherNotes.isEmpty)
                      ? _buildEmpty()
                      : CustomScrollView(
                          slivers: [
                            if (pinnedNotes.isNotEmpty) ...[
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                                  child: Row(children: [
                                    const Icon(LucideIcons.pin, size: 12, color: Colors.grey),
                                    const SizedBox(width: 6),
                                    Text('PINNED', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.grey.shade400, letterSpacing: 1.5)),
                                  ]),
                                ),
                              ),
                              SliverPadding(
                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                sliver: SliverGrid(
                                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.85),
                                  delegate: SliverChildBuilderDelegate(
                                    (ctx, i) => _buildNoteCard(pinnedNotes[i]),
                                    childCount: pinnedNotes.length,
                                  ),
                                ),
                              ),
                            ],
                            if (otherNotes.isNotEmpty) ...[
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                                  child: Text('ALL NOTES', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.grey.shade400, letterSpacing: 1.5)),
                                ),
                              ),
                              SliverPadding(
                                padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                                sliver: SliverGrid(
                                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.85),
                                  delegate: SliverChildBuilderDelegate(
                                    (ctx, i) => _buildNoteCard(otherNotes[i]),
                                    childCount: otherNotes.length,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.large(
        onPressed: () => _showNoteEditor(),
        backgroundColor: const Color(0xFF6366F1),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: const Icon(LucideIcons.edit3, size: 30),
      ),
    );
  }

  Widget _buildNoteCard(Note note) {
    final bg = _noteColors[note.color] ?? Colors.white;
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

    return GestureDetector(
      onTap: () => _showNoteEditor(note: note),
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(note.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Color(0xFF1E293B))),
                ),
                GestureDetector(
                  onTap: () => _togglePin(note),
                  child: Icon(note.isPinned ? LucideIcons.pinOff : LucideIcons.pin,
                    size: 14, color: note.isPinned ? const Color(0xFF6366F1) : Colors.grey.shade300),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Text(note.content, maxLines: 6, overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.grey.shade500, fontSize: 12, height: 1.6, fontWeight: FontWeight.w500)),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${note.updatedAt.day} ${months[note.updatedAt.month - 1]}',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.grey.shade300)),
                GestureDetector(
                  onTap: () => _deleteNote(note),
                  child: Icon(LucideIcons.trash2, size: 13, color: Colors.grey.shade300),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(color: const Color(0xFF6366F1).withOpacity(0.06), shape: BoxShape.circle),
            child: const Icon(LucideIcons.stickyNote, size: 52, color: Color(0xFF6366F1)),
          ),
          const SizedBox(height: 20),
          const Text('No notes yet', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF1E293B))),
          const SizedBox(height: 8),
          Text('Tap + to capture your first thought', style: TextStyle(color: Colors.grey.shade400, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
