# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
# Запуск приложения
flutter run

# Сборка APK
flutter build apk --release

# Проверка кода
flutter analyze

# Тесты
flutter test

# Запуск одного теста
flutter test test/widget_test.dart
```

## Architecture

Flutter + Supabase приложение для изучения слов с карточками.

**Tech stack:** Flutter (Android), Supabase (auth + PostgreSQL), Riverpod (state), go_router (routing)

**Feature-based structure:**
```
lib/
  main.dart                          # Точка входа, инициализация Supabase + ProviderScope
  core/
    constants/supabase_constants.dart  # URL и anon key Supabase (заполнить перед запуском)
    theme/app_theme.dart               # Material 3 тема
    router/app_router.dart             # go_router с редиректом по auth состоянию
  models/
    dictionary.dart / word.dart        # Data классы с fromJson/toJson
  features/
    auth/
      providers/auth_provider.dart     # supabaseProvider, authStateProvider, AuthNotifier
      screens/                         # LoginScreen, RegisterScreen
    dictionaries/
      providers/dictionaries_provider.dart  # AsyncNotifier, CRUD
      screens/dictionaries_screen.dart      # Список словарей + bottom sheet создания
    words/
      providers/words_provider.dart    # FamilyAsyncNotifier(dictionaryId), CRUD
      screens/words_screen.dart        # Список слов + bottom sheet добавления
    study/
      screens/study_screen.dart        # Flashcards с CardSwiper (свайп влево=учу, вправо=знаю)
```

## Key patterns

- **Auth flow:** `authStateProvider` (StreamProvider) → `routerProvider` редиректит `/login` ↔ `/`
- **Data loading:** все провайдеры используют `ref.invalidateSelf()` после мутаций
- **Words provider:** `wordsProvider(dictionaryId)` — Family провайдер, `arg` = dictionaryId
- **Navigation to words:** `/dictionary/:id?name=...` — имя передаётся как query параметр

## Supabase setup

1. Создать проект на [supabase.com](https://supabase.com)
2. Запустить `supabase_schema.sql` в **SQL Editor** (создаёт таблицы + RLS политики)
3. Скопировать Project URL и anon key из **Settings → API**
4. Вставить в `lib/core/constants/supabase_constants.dart`

## Before first run

Заполнить `lib/core/constants/supabase_constants.dart`:
```dart
static const String supabaseUrl = 'https://xxxx.supabase.co';
static const String supabaseAnonKey = 'eyJ...';
```
