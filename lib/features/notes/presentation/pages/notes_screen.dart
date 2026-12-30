import 'package:flutter/material.dart';
import 'package:BusinessHubPro/app/localization/app_localizations.dart';

import 'package:BusinessHubPro/features/notes/data/datasources/notes_db.dart';
import 'package:BusinessHubPro/features/notes/data/models/note.dart';
import 'note_form_dialog.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final _searchController = TextEditingController();
  List<Note> _notes = const [];
  bool _loading = true;

  List<Note> get _filteredNotes {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _notes;
    return _notes
        .where((note) => note.title.toLowerCase().contains(query) ||
            note.details.toLowerCase().contains(query))
        .toList(growable: false);
  }

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadNotes() async {
    if (!mounted) return;
    setState(() => _loading = true);
    try {
      final notes = await NotesDB().getNotes();
      if (!mounted) return;
      setState(() {
        _notes = notes;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
      _showError(error);
    }
  }

  Future<void> _openEditor([Note? note]) async {
    final result = await showDialog<Note>(
      context: context,
      builder: (_) => NoteFormDialog(note: note),
    );
    if (result == null) return;
    try {
      if (note == null) {
        await NotesDB().insertNote(result);
      } else {
        await NotesDB().updateNote(result);
      }
      await _loadNotes();
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _openPreview(Note note) async {
    final shouldEdit = await showDialog<bool>(
      context: context,
      builder: (_) => _NotePreviewDialog(note: note),
    );
    if (shouldEdit == true && mounted) {
      await _openEditor(note);
    }
  }

  Future<void> _delete(Note note) async {
    final loc = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(loc.delete),
        content: Text('${loc.delete} “${note.title}”?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(loc.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(loc.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || note.id == null) return;
    try {
      await NotesDB().deleteNote(note.id!);
      await _loadNotes();
    } catch (error) {
      _showError(error);
    }
  }

  void _showError(Object error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error.toString())),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final notes = _filteredNotes;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.notes),
        actions: [
          IconButton(
            onPressed: _loadNotes,
            icon: const Icon(Icons.refresh),
            tooltip: loc.refresh,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openEditor,
        icon: const Icon(Icons.add),
        label: Text(loc.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: loc.search,
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.clear),
                      ),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : notes.isEmpty
                    ? _EmptyNotesState(
                        hasSearch: _searchController.text.isNotEmpty,
                        onAdd: _openEditor,
                      )
                    : RefreshIndicator(
                        onRefresh: _loadNotes,
                        child: GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                          gridDelegate:
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 360,
                            mainAxisExtent: 220,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                          ),
                          itemCount: notes.length,
                          itemBuilder: (_, index) => _NoteCard(
                            note: notes[index],
                            onOpen: () => _openPreview(notes[index]),
                            onEdit: () => _openEditor(notes[index]),
                            onDelete: () => _delete(notes[index]),
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  final Note note;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _NoteCard({
    required this.note,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final color = Color(int.parse(note.color.substring(1), radix: 16) | 0xFF000000);
    final foreground = color.computeLuminance() > 0.55
        ? Colors.black87
        : Colors.white;
    return Card(
      color: color,
      elevation: 1,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      note.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: foreground,
                          ),
                    ),
                  ),
                  PopupMenuButton<_NoteAction>(
                    icon: Icon(Icons.more_vert, color: foreground),
                    onSelected: (action) {
                      if (action == _NoteAction.edit) onEdit();
                      if (action == _NoteAction.delete) onDelete();
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: _NoteAction.edit,
                        child: ListTile(
                          leading: Icon(Icons.edit_outlined),
                          title: Text(AppLocalizations.of(context)!.edit),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      PopupMenuItem(
                        value: _NoteAction.delete,
                        child: ListTile(
                          leading: Icon(Icons.delete_outline),
                          title: Text(AppLocalizations.of(context)!.delete),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const Divider(),
              Expanded(
                child: Text(
                  note.details,
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: foreground, height: 1.4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _NoteAction { edit, delete }

class _NotePreviewDialog extends StatelessWidget {
  final Note note;

  const _NotePreviewDialog({required this.note});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final color = Color(int.parse(note.color.substring(1), radix: 16) | 0xFF000000);
    final foreground = color.computeLuminance() > 0.55
        ? Colors.black87
        : Colors.white;

    return AlertDialog(
      backgroundColor: color,
      title: Text(
        note.title,
        style: TextStyle(color: foreground, fontWeight: FontWeight.bold),
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, minWidth: 280),
        child: SingleChildScrollView(
          child: Text(
            note.details,
            style: TextStyle(color: foreground, height: 1.5),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(loc.cancel, style: TextStyle(color: foreground)),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.pop(context, true),
          icon: const Icon(Icons.edit_outlined),
          label: Text(loc.edit),
        ),
      ],
    );
  }
}

class _EmptyNotesState extends StatelessWidget {
  final bool hasSearch;
  final VoidCallback onAdd;

  const _EmptyNotesState({required this.hasSearch, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasSearch ? Icons.search_off_rounded : Icons.note_alt_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 12),
            Text(
              loc.noItemsFound,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (!hasSearch) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: Text(loc.add),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
