import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/word.dart';
import '../../words/providers/words_provider.dart';

class StudyScreen extends ConsumerWidget {
  final String dictionaryId;

  const StudyScreen({super.key, required this.dictionaryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wordsAsync = ref.watch(wordsProvider(dictionaryId));

    return Scaffold(
      appBar: AppBar(title: const Text('Карточки')),
      body: wordsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Ошибка: $e')),
        data: (words) {
          if (words.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.style_outlined, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Нет слов для изучения',
                    style: TextStyle(color: Colors.grey, fontSize: 18),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Добавьте слова в словарь',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          if (words.length < 2) {
            return _SingleCardView(word: words.first);
          }

          return _CardSwiperView(words: words);
        },
      ),
    );
  }
}

class _CardSwiperView extends StatefulWidget {
  final List<Word> words;
  const _CardSwiperView({required this.words});

  @override
  State<_CardSwiperView> createState() => _CardSwiperViewState();
}

class _CardSwiperViewState extends State<_CardSwiperView> {
  final CardSwiperController _controller = CardSwiperController();
  int _remaining = 0;
  int _known = 0;
  int _learning = 0;

  @override
  void initState() {
    super.initState();
    _remaining = widget.words.length;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatChip(
                label: 'Осталось',
                value: _remaining,
                color: Colors.blue,
              ),
              _StatChip(label: 'Знаю', value: _known, color: Colors.green),
              _StatChip(label: 'Учу', value: _learning, color: Colors.orange),
            ],
          ),
        ),
        Expanded(
          child: CardSwiper(
            controller: _controller,
            cardsCount: widget.words.length,
            onSwipe: (prev, current, direction) {
              setState(() {
                _remaining =
                    (widget.words.length - (current ?? widget.words.length));
                if (direction == CardSwiperDirection.right) {
                  _known++;
                } else if (direction == CardSwiperDirection.left) {
                  _learning++;
                }
              });
              return true;
            },
            onEnd: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Сессия завершена!'),
                  content: Text('Знаю: $_known\nУчу: $_learning'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
            },
            numberOfCardsDisplayed: 2,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),

            cardBuilder: (ctx, index, realIndex, showingPercent) =>
                _FlashCard(word: widget.words[index]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _SwipeButton(
                icon: Icons.close,
                color: Colors.orange,
                label: 'Учу',
                onTap: () => _controller.swipe(CardSwiperDirection.left),
              ),
              _SwipeButton(
                icon: Icons.check,
                color: Colors.green,
                label: 'Знаю',
                onTap: () => _controller.swipe(CardSwiperDirection.right),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FlashCard extends StatefulWidget {
  final Word word;
  const _FlashCard({required this.word});

  @override
  State<_FlashCard> createState() => _FlashCardState();
}

class _FlashCardState extends State<_FlashCard> {
  bool _showTranslation = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _showTranslation = !_showTranslation),
      child: SizedBox.expand(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _showTranslation
              ? _CardFace(
                  key: const ValueKey('translation'),
                  title: widget.word.translation,
                  subtitle: widget.word.example,
                  color: const Color(0xFF6C63FF),
                  textColor: Colors.white,
                  hint: 'Перевод',
                )
              : _CardFace(
                  key: const ValueKey('original'),
                  title: widget.word.original,
                  subtitle: 'Нажмите чтобы увидеть перевод',
                  color: Colors.white,
                  textColor: Colors.black87,
                  hint: 'Слово',
                ),
        ),
      ),
    );
  }
}

class _CardFace extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Color color;
  final Color textColor;
  final String hint;

  const _CardFace({
    super.key,
    required this.title,
    this.subtitle,
    required this.color,
    required this.textColor,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              hint,
              style: TextStyle(
                color: textColor.withValues(alpha: 0.5),
                fontSize: 12,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textColor,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (subtitle != null && subtitle!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: textColor.withValues(alpha: 0.7),
                  fontSize: 14,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SingleCardView extends StatelessWidget {
  final Word word;
  const _SingleCardView({required this.word});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: _FlashCard(word: word),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _StatChip({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value.toString(),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}

class _SwipeButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  const _SwipeButton({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.1),
              border: Border.all(color: color, width: 2),
            ),
            child: Icon(icon, color: color, size: 32),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: color, fontSize: 12)),
      ],
    );
  }
}
