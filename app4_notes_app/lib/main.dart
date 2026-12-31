import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Daybook',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6356C9)),
      scaffoldBackgroundColor: const Color(0xFFF7F6FA),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    ),
    home: const NotesHome(),
  );
}

class Note {
  Note({
    required this.id,
    required this.title,
    required this.body,
    required this.updatedAt,
    this.isDone = false,
    this.isPinned = false,
  });
  final String id;
  String title;
  String body;
  DateTime updatedAt;
  bool isDone;
  bool isPinned;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'updatedAt': updatedAt.toIso8601String(),
    'isDone': isDone,
    'isPinned': isPinned,
  };
  factory Note.fromJson(Map<String, dynamic> json) => Note(
    id: json['id'] as String,
    title: json['title'] as String,
    body: json['body'] as String,
    updatedAt: DateTime.parse(json['updatedAt'] as String),
    isDone: json['isDone'] as bool? ?? false,
    isPinned: json['isPinned'] as bool? ?? false,
  );
}

class NotesHome extends StatefulWidget {
  const NotesHome({super.key});
  @override
  State<NotesHome> createState() => _NotesHomeState();
}

class _NotesHomeState extends State<NotesHome> {
  static const _storageKey = 'daybook_notes_v1';
  final _search = TextEditingController();
  List<Note> _notes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null) {
      try {
        _notes = (jsonDecode(raw) as List<dynamic>)
            .map((item) => Note.fromJson(item as Map<String, dynamic>))
            .toList();
      } catch (_) {
        _notes = [];
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _saveNotes() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(_notes.map((note) => note.toJson()).toList()),
    );
  }

  List<Note> get _filtered {
    final query = _search.text.trim().toLowerCase();
    final filtered = _notes
        .where(
          (note) =>
              query.isEmpty ||
              note.title.toLowerCase().contains(query) ||
              note.body.toLowerCase().contains(query),
        )
        .toList();
    filtered.sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return filtered;
  }

  Future<void> _edit([Note? note]) async {
    final result = await Navigator.of(context)
        .push<Note>(MaterialPageRoute(builder: (_) => NoteEditor(note: note)));
    if (result == null || !mounted) return;
    setState(() {
      final index = _notes.indexWhere((item) => item.id == result.id);
      if (index == -1) {
        _notes.add(result);
      } else {
        _notes[index] = result;
      }
    });
    await _saveNotes();
  }

  Future<void> _delete(Note note) async {
    setState(() => _notes.removeWhere((item) => item.id == note.id));
    await _saveNotes();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('“${note.title}” deleted'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () async {
            setState(() => _notes.add(note));
            await _saveNotes();
          },
        ),
      ),
    );
  }

  Future<void> _toggle(Note note, {bool? pin}) async {
    setState(() {
      if (pin != null) {
        note.isPinned = pin;
      } else {
        note.isDone = !note.isDone;
      }
      note.updatedAt = DateTime.now();
    });
    await _saveNotes();
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered;
    final completed = _notes.where((note) => note.isDone).length;
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'YOUR SPACE',
              style: TextStyle(
                fontSize: 10,
                letterSpacing: 1.7,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'Daybook',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => _edit(),
            tooltip: 'Create note',
            icon: const Icon(Icons.add_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
              children: [
                Container(
                  padding: const EdgeInsets.all(21),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF7365D6), Color(0xFF5144AE)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'A LITTLE SPACE TO THINK',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 9,
                                letterSpacing: 1.4,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _notes.isEmpty
                                  ? 'Capture a thought.\nMake it yours.'
                                  : 'You have ${_notes.length - completed} things in progress.',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Text(
                              '$completed completed · saved on this device',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.auto_awesome_rounded,
                        color: Colors.white,
                        size: 34,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 19),
                TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search notes and tasks',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _search.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(17),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Your notes',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${items.length} items',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (items.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 35,
                        horizontal: 20,
                      ),
                      child: Column(
                        children: [
                          Icon(
                            _search.text.isEmpty
                                ? Icons.note_add_outlined
                                : Icons.search_off_rounded,
                            size: 35,
                            color: Theme.of(context).colorScheme.primary
                                .withValues(alpha: .6),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _search.text.isEmpty
                                ? 'Your notebook starts here'
                                : 'No notes match that search',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _search.text.isEmpty
                                ? 'Tap + to save a note or task.'
                                : 'Try another title or keyword.',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...items.map((note) => _noteCard(note)),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(),
        icon: const Icon(Icons.edit_note_rounded),
        label: const Text('New note'),
      ),
    );
  }

  Widget _noteCard(Note note) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => _edit(note),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 13, 8, 13),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: () => _toggle(note),
              icon: Icon(
                note.isDone
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: note.isDone ? const Color(0xFF24745D) : Colors.grey,
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            note.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              decoration: note.isDone
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (note.isPinned)
                          const Padding(
                            padding: EdgeInsets.only(left: 5),
                            child: Icon(
                              Icons.push_pin_rounded,
                              size: 14,
                              color: Color(0xFF6356C9),
                            ),
                          ),
                      ],
                    ),
                    if (note.body.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Text(
                          note.body,
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: 12,
                            height: 1.35,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        _dateLabel(note.updatedAt),
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Note options',
              onSelected: (value) {
                if (value == 'pin') _toggle(note, pin: !note.isPinned);
                if (value == 'delete') _delete(note);
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'pin',
                  child: Text(note.isPinned ? 'Unpin' : 'Pin'),
                ),
                const PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
              icon: const Icon(Icons.more_vert_rounded),
            ),
          ],
        ),
      ),
    ),
  );

  String _dateLabel(DateTime value) =>
      '${value.day}/${value.month}/${value.year} · ${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
}

class NoteEditor extends StatefulWidget {
  const NoteEditor({super.key, this.note});
  final Note? note;
  @override
  State<NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<NoteEditor> {
  late final TextEditingController _title;
  late final TextEditingController _body;
  late bool _done;
  late bool _pinned;
  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.note?.title ?? '');
    _body = TextEditingController(text: widget.note?.body ?? '');
    _done = widget.note?.isDone ?? false;
    _pinned = widget.note?.isPinned ?? false;
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  void _save() {
    if (_title.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Give your note a title first.')),
      );
      return;
    }
    Navigator.pop(
      context,
      Note(
        id: widget.note?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        title: _title.text.trim(),
        body: _body.text.trim(),
        updatedAt: DateTime.now(),
        isDone: _done,
        isPinned: _pinned,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.note == null ? 'New note' : 'Edit note',
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      actions: [
        IconButton(
          onPressed: () => setState(() => _pinned = !_pinned),
          tooltip: _pinned ? 'Unpin note' : 'Pin note',
          icon: Icon(
            _pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
          ),
        ),
        const SizedBox(width: 5),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
      children: [
        TextField(
          controller: _title,
          maxLength: 80,
          textCapitalization: TextCapitalization.sentences,
          style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
          decoration: const InputDecoration(
            hintText: 'Give it a title',
            border: InputBorder.none,
            counterText: '',
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(
              _done
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: Theme.of(context).colorScheme.primary,
              size: 19,
            ),
            const SizedBox(width: 8),
            const Text('Mark as completed'),
            const Spacer(),
            Switch(value: _done, onChanged: (v) => setState(() => _done = v)),
          ],
        ),
        const Divider(height: 25),
        TextField(
          controller: _body,
          minLines: 12,
          maxLines: null,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'Start writing…',
            border: InputBorder.none,
          ),
          style: const TextStyle(fontSize: 15, height: 1.65),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: _save,
          icon: const Icon(Icons.check_rounded),
          label: const Text('Save note'),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 15),
          ),
        ),
      ],
    ),
  );
}
