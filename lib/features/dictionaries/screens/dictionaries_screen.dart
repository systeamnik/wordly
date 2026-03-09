import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/dictionaries_provider.dart';
import '../../../features/auth/providers/auth_provider.dart';

class DictionariesScreen extends ConsumerWidget {
  const DictionariesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dictionariesAsync = ref.watch(dictionariesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Мои словари'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authNotifierProvider.notifier).signOut(),
          ),
        ],
      ),
      body: dictionariesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Ошибка: $e')),
        data: (dictionaries) {
          if (dictionaries.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.menu_book_outlined, size: 80, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    'Нет словарей',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  const Text('Создайте первый словарь', style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: dictionaries.length,
            itemBuilder: (context, index) {
              final dict = dictionaries[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFF6C63FF),
                    child: Icon(Icons.book, color: Colors.white),
                  ),
                  title: Text(dict.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${dict.sourceLanguage} → ${dict.targetLanguage}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.school_outlined),
                        tooltip: 'Учить',
                        onPressed: () => context.push('/study/${dict.id}'),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () => _confirmDelete(context, ref, dict.id, dict.name),
                      ),
                    ],
                  ),
                  onTap: () => context.push('/dictionary/${dict.id}?name=${Uri.encodeComponent(dict.name)}'),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateDialog(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Новый словарь'),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, String id, String name) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить словарь?'),
        content: Text('Словарь "$name" и все слова будут удалены.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              ref.read(dictionariesProvider.notifier).delete(id);
              Navigator.pop(ctx);
            },
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
  }

  void _showCreateDialog(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => const _CreateDictionarySheet(),
    );
  }
}

class _CreateDictionarySheet extends ConsumerStatefulWidget {
  const _CreateDictionarySheet();

  @override
  ConsumerState<_CreateDictionarySheet> createState() => _CreateDictionarySheetState();
}

class _CreateDictionarySheetState extends ConsumerState<_CreateDictionarySheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String _sourceLang = 'Английский';
  String _targetLang = 'Русский';
  bool _isLoading = false;

  static const _languages = [
    'Русский', 'Английский', 'Немецкий', 'Французский',
    'Испанский', 'Итальянский', 'Китайский', 'Японский',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    await ref.read(dictionariesProvider.notifier).create(
          name: _nameController.text.trim(),
          sourceLanguage: _sourceLang,
          targetLanguage: _targetLang,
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
            Text('Новый словарь', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 20),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Название словаря',
                hintText: 'например: Бизнес-английский',
              ),
              validator: (v) => (v == null || v.isEmpty) ? 'Введите название' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _sourceLang,
              decoration: const InputDecoration(labelText: 'Язык слов'),
              items: _languages
                  .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                  .toList(),
              onChanged: (v) => setState(() => _sourceLang = v!),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _targetLang,
              decoration: const InputDecoration(labelText: 'Язык перевода'),
              items: _languages
                  .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                  .toList(),
              onChanged: (v) => setState(() => _targetLang = v!),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _isLoading ? null : _create,
              child: _isLoading
                  ? const SizedBox(
                      height: 20, width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Создать'),
            ),
          ],
        ),
      ),
    );
  }
}
