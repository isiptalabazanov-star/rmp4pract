import 'dart:async';

import 'package:flutter/material.dart';

void main() {
  runApp(const NotesApp());
}

class Note {
  Note(this.text, {this.isImportant = false});

  String text;
  bool isImportant;
}

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Заметки',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const NotesPage(),
    );
  }
}

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final List<Note> _notes = <Note>[];
  Note? _editingNote;
  Note? _pendingTapNote;
  Timer? _tapTimer;

  bool get _isEditing => _editingNote != null;

  @override
  void dispose() {
    _tapTimer?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleTap(Note note) {
    if (_pendingTapNote == note && _tapTimer != null) {
      _tapTimer!.cancel();
      _tapTimer = null;
      _pendingTapNote = null;
      _toggleImportant(note);
      return;
    }
    _tapTimer?.cancel();
    _pendingTapNote = note;
    _tapTimer = Timer(const Duration(milliseconds: 300), () {
      _tapTimer = null;
      _pendingTapNote = null;
      _openNote(note);
    });
  }

  void _cancelPendingTap() {
    _tapTimer?.cancel();
    _tapTimer = null;
    _pendingTapNote = null;
  }

  void _saveNote() {
    final String text = _controller.text.trim();
    if (text.isEmpty) {
      return;
    }
    setState(() {
      if (_editingNote != null) {
        _editingNote!.text = text;
        _editingNote = null;
      } else {
        _notes.add(Note(text));
      }
      _controller.clear();
    });
  }

  void _editNote(Note note) {
    _cancelPendingTap();
    setState(() {
      _controller.text = note.text;
      _controller.selection = TextSelection.fromPosition(
        TextPosition(offset: _controller.text.length),
      );
      _editingNote = note;
    });
    _focusNode.requestFocus();
  }

  void _deleteNote(Note note) {
    if (_pendingTapNote == note) {
      _cancelPendingTap();
    }
    setState(() {
      _notes.remove(note);
      if (identical(_editingNote, note)) {
        _editingNote = null;
        _controller.clear();
      }
    });
  }

  void _cancelEditing() {
    setState(() {
      _editingNote = null;
      _controller.clear();
    });
  }

  void _toggleImportant(Note note) {
    setState(() {
      note.isImportant = !note.isImportant;
    });
  }

  void _restoreStatus(Note note) {
    if (!note.isImportant) {
      return;
    }
    setState(() {
      note.isImportant = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Статус заметки восстановлен')),
    );
  }

  void _openNote(Note note) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Заметка'),
          content: SingleChildScrollView(child: Text(note.text)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Закрыть'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Заметки'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _controller,
              focusNode: _focusNode,
              maxLines: 3,
              minLines: 1,
              decoration: const InputDecoration(
                labelText: 'Текст заметки',
                hintText: 'Введите заметку...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _saveNote,
                    icon: Icon(_isEditing ? Icons.check : Icons.save),
                    label: Text(_isEditing ? 'Обновить' : 'Сохранить'),
                  ),
                ),
                if (_isEditing) ...[
                  const SizedBox(width: 12),
                  OutlinedButton(
                    onPressed: _cancelEditing,
                    child: const Text('Отмена'),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _notes.isEmpty
                  ? const Center(child: Text('Список заметок пуст'))
                  : ListView.builder(
                      itemCount: _notes.length,
                      itemBuilder: (context, index) {
                        final Note note = _notes[index];
                        return Dismissible(
                          key: ObjectKey(note),
                          direction: DismissDirection.horizontal,
                          background: Container(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            alignment: Alignment.centerLeft,
                            decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.restore, color: Colors.white),
                                SizedBox(width: 8),
                                Text(
                                  'Обычный статус',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                          secondaryBackground: Container(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            alignment: Alignment.centerRight,
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Удалить',
                                  style: TextStyle(color: Colors.white),
                                ),
                                SizedBox(width: 8),
                                Icon(Icons.delete, color: Colors.white),
                              ],
                            ),
                          ),
                          confirmDismiss: (DismissDirection direction) async {
                            if (direction == DismissDirection.startToEnd) {
                              _restoreStatus(note);
                              return false;
                            }
                            return true;
                          },
                          onDismissed: (DismissDirection direction) {
                            _deleteNote(note);
                          },
                          child: Card(
                            color: note.isImportant
                                ? Colors.amber.shade100
                                : null,
                            child: ListTile(
                              leading: CircleAvatar(
                                child: Text('${index + 1}'),
                              ),
                              title: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      note.text,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (note.isImportant) const Text(' ⭐️'),
                                ],
                              ),
                              onTap: () => _handleTap(note),
                              onLongPress: () => _editNote(note),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit),
                                    tooltip: 'Редактировать',
                                    onPressed: () => _editNote(note),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete),
                                    tooltip: 'Удалить',
                                    onPressed: () => _deleteNote(note),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
