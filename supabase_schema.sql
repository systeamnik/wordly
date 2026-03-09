-- ============================================
-- Wordly - Supabase Database Schema
-- Запустите этот SQL в Supabase SQL Editor
-- ============================================

-- Таблица словарей
create table public.dictionaries (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references auth.users(id) on delete cascade not null,
  name text not null,
  source_language text not null,
  target_language text not null,
  created_at timestamptz default now() not null
);

-- Таблица слов
create table public.words (
  id uuid default gen_random_uuid() primary key,
  dictionary_id uuid references public.dictionaries(id) on delete cascade not null,
  original text not null,
  translation text not null,
  example text,
  created_at timestamptz default now() not null
);

-- Row Level Security (RLS) - важно для безопасности
alter table public.dictionaries enable row level security;
alter table public.words enable row level security;

-- Политики для словарей: пользователь видит только свои
create policy "Users can view own dictionaries"
  on public.dictionaries for select
  using (auth.uid() = user_id);

create policy "Users can insert own dictionaries"
  on public.dictionaries for insert
  with check (auth.uid() = user_id);

create policy "Users can delete own dictionaries"
  on public.dictionaries for delete
  using (auth.uid() = user_id);

-- Политики для слов: через связь со словарём
create policy "Users can view words in own dictionaries"
  on public.words for select
  using (
    exists (
      select 1 from public.dictionaries
      where id = dictionary_id and user_id = auth.uid()
    )
  );

create policy "Users can insert words in own dictionaries"
  on public.words for insert
  with check (
    exists (
      select 1 from public.dictionaries
      where id = dictionary_id and user_id = auth.uid()
    )
  );

create policy "Users can delete words in own dictionaries"
  on public.words for delete
  using (
    exists (
      select 1 from public.dictionaries
      where id = dictionary_id and user_id = auth.uid()
    )
  );
