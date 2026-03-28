import 'package:flutter/material.dart';
import 'package:prakt8_shop/models/note.dart';
import 'package:prakt8_shop/services/notes_repository.dart';

class NotesTab extends StatefulWidget {
  const NotesTab({super.key, required this.repository});

  final NotesRepository repository;

  @override
  State<NotesTab> createState() => _NotesTabState();
}

class _NotesTabState extends State<NotesTab> {
  Future<void> _showNoteDialog({Note? existing}) async {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final textCtrl = TextEditingController(text: existing?.text ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Новая заметка' : 'Редактировать'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'title (string)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: textCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'text (string)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
    final title = titleCtrl.text.trim();
    final text = textCtrl.text.trim();
    titleCtrl.dispose();
    textCtrl.dispose();
    if (ok != true || !mounted) return;
    if (title.isEmpty && text.isEmpty) return;
    try {
      if (existing == null) {
        await widget.repository.add(title: title, text: text);
      } else {
        await widget.repository.update(
          id: existing.id,
          title: title,
          text: text,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<List<Note>>(
        stream: widget.repository.watchNotes(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Ошибка: ${snap.error}\n'
                  'Проверьте коллекцию notes и имена полей (title, text, createdAt).',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snap.data!;
          if (list.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Нет заметок. Нажмите + чтобы добавить.'),
                  const SizedBox(height: 8),
                  Text(
                    'Поля в Firestore: title, text, createdAt (timestamp)',
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final n = list[i];
              final subtitle = n.createdAt != null
                  ? '${n.text}\n${n.createdAt}'
                  : n.text;
              return Card(
                child: ListTile(
                  title: Text(
                    n.title.isEmpty ? '(без заголовка)' : n.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  subtitle: Text(subtitle),
                  isThreeLine: n.createdAt != null,
                  onTap: () => _showNoteDialog(existing: n),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Удалить',
                    onPressed: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Удалить заметку?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Нет'),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Да'),
                            ),
                          ],
                        ),
                      );
                      if (ok == true && context.mounted) {
                        try {
                          await widget.repository.delete(n.id);
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('$e')),
                            );
                          }
                        }
                      }
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showNoteDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
