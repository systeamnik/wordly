import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../models/dictionary.dart';

final dictionariesProvider =
    AsyncNotifierProvider<DictionariesNotifier, List<Dictionary>>(DictionariesNotifier.new);

class DictionariesNotifier extends AsyncNotifier<List<Dictionary>> {
  @override
  Future<List<Dictionary>> build() async {
    return _fetchDictionaries();
  }

  Future<List<Dictionary>> _fetchDictionaries() async {
    final client = ref.read(supabaseProvider);
    final user = client.auth.currentUser;
    if (user == null) return [];

    final response = await client
        .from('dictionaries')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false);

    return (response as List).map((e) => Dictionary.fromJson(e)).toList();
  }

  Future<void> create({
    required String name,
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    final client = ref.read(supabaseProvider);
    final user = client.auth.currentUser;
    if (user == null) return;

    await client.from('dictionaries').insert({
      'user_id': user.id,
      'name': name,
      'source_language': sourceLanguage,
      'target_language': targetLanguage,
    });

    ref.invalidateSelf();
  }

  Future<void> delete(String id) async {
    final client = ref.read(supabaseProvider);
    await client.from('dictionaries').delete().eq('id', id);
    ref.invalidateSelf();
  }
}
