import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/words_provider.dart';

class WordsScreen extends ConsumerWidget {
  final String dictionaryId;
  final String dictionaryName;

  const WordsScreen({
    super.key,
    required this.dictionaryId,
    required this.dictionaryName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wordsAsync = ref.watch(wordsProvider(dictionaryId));

    return Scaffold(
      appBar: AppBar(
        title: Text(dictionaryName),
        actions: [
          IconButton(
            icon: const Icon(Icons.school_outlined),
            tooltip: 'Учить',
            onPressed: () => context.push('/study/$dictionaryId'),
          ),
        ],
      ),
      body: wordsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Ошибка: $e')),
        data: (words) {
          if (words.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.text_fields, size: 80, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    'Нет слов',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  const Text('Добавьте первое слово', style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: words.length,
            itemBuilder: (context, index) {
              final word = words[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text(word.original, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(word.translation, style: const TextStyle(color: Color(0xFF6C63FF))),
                      if (word.example != null && word.example!.isNotEmpty)
                        Text(
                          word.example!,
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () =>
                        ref.read(wordsProvider(dictionaryId).notifier).deleteWord(word.id),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddWordSheet(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Добавить слово'),
      ),
    );
  }

  void _showAddWordSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _AddWordSheet(dictionaryId: dictionaryId),
    );
  }
}

class _AddWordSheet extends ConsumerStatefulWidget {
  final String dictionaryId;
  const _AddWordSheet({required this.dictionaryId});

  @override
  ConsumerState<_AddWordSheet> createState() => _AddWordSheetState();
}

class _AddWordSheetState extends ConsumerState<_AddWordSheet> {
  final _formKey = GlobalKey<FormState>();
  final _originalController = TextEditingController();
  final _translationController = TextEditingController();
  final _exampleController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _originalController.dispose();
    _translationController.dispose();
    _exampleController.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    await ref.read(wordsProvider(widget.dictionaryId).notifier).addWord(
          original: _originalController.text.trim(),
          translation: _translationController.text.trim(),
          example: _exampleController.text.trim(),
        );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24, right: 24, top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Новое слово', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 20),
            TextFormField(
              controller: _originalController,
              decoration: const InputDecoration(labelText: 'Слово'),
              validator: (v) => (v == null || v.isEmpty) ? 'Введите слово' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _translationController,
              decoration: const InputDecoration(labelText: 'Перевод'),
              validator: (v) => (v == null || v.isEmpty) ? 'Введите перевод' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _exampleController,
              decoration: const InputDecoration(
                labelText: 'Пример (необязательно)',
                hintText: 'Пример использования...',
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _isLoading ? null : _add,
              child: _isLoading
                  ? const SizedBox(
                      height: 20, width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Добавить'),
            ),
          ],
        ),
      ),
    );
  }
}
