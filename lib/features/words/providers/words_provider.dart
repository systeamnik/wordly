import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../models/word.dart';

final wordsProvider = AsyncNotifierProviderFamily<WordsNotifier, List<Word>, String>(
  WordsNotifier.new,
);

class WordsNotifier extends FamilyAsyncNotifier<List<Word>, String> {
  @override
  Future<List<Word>> build(String dictionaryId) async {
    return _fetchWords(dictionaryId);
  }

  Future<List<Word>> _fetchWords(String dictionaryId) async {
    final client = ref.read(supabaseProvider);
    final response = await client
        .from('words')
        .select()
        .eq('dictionary_id', dictionaryId)
        .order('created_at', ascending: false);

    return (response as List).map((e) => Word.fromJson(e)).toList();
  }

  Future<void> addWord({
    required String original,
    required String translation,
    String? example,
  }) async {
    final client = ref.read(supabaseProvider);
    await client.from('words').insert({
      'dictionary_id': arg,
      'original': original,
      'translation': translation,
      if (example != null && example.isNotEmpty) 'example': example,
    });
    ref.invalidateSelf();
  }

  Future<void> deleteWord(String wordId) async {
    final client = ref.read(supabaseProvider);
    await client.from('words').delete().eq('id', wordId);
    ref.invalidateSelf();
  }
}
