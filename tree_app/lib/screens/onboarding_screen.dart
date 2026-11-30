import 'package:flutter/material.dart';
import '../models/tree_type.dart';
import '../widgets/tree_canvas.dart';
import 'tree_selection_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  static const _pages = [
    _OnboardingPage(
      health: 45,
      title: 'Добро пожаловать!',
      body:
          'Tree Habit — это приложение, в котором ваши привычки влияют на жизнь живого дерева.\n\nВыполняйте задачи каждый день — и дерево будет расти и цвести.',
    ),
    _OnboardingPage(
      health: 100,
      title: 'Как ухаживать',
      body:
          'Каждый день отмечайте выполненные привычки.\n\n✅ 80%+ выполнено — +10 здоровья\n🌿 50–79% — +5 здоровья\n❌ Меньше 50% — −10 здоровья и серия сбрасывается.',
    ),
    _OnboardingPage(
      health: 5,
      title: 'Не дайте дереву умереть',
      body:
          'Если здоровье упадёт до нуля — дерево засохнет.\n\nНо не расстраивайтесь — вы всегда можете начать заново. Главное — не бросать привычки надолго!',
    ),
  ];

  void _next() {
    if (_page < _pages.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _finish();
    }
  }

  void _finish() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => const TreeSelectionScreen(isFirstRun: true),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                onPageChanged: (i) => setState(() => _page = i),
                itemCount: _pages.length,
                itemBuilder: (_, i) => _pages[i],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _pages.length,
                      (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _page == i ? 20 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _page == i
                              ? scheme.primary
                              : scheme.primary.withAlpha(60),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      if (_page > 0)
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _controller.previousPage(
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeInOut,
                            ),
                            child: const Text('Назад'),
                          ),
                        ),
                      if (_page > 0) const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: FilledButton(
                          onPressed: _next,
                          child: Text(
                            _page == _pages.length - 1
                                ? 'Посадить дерево!'
                                : 'Далее',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final int health;
  final String title;
  final String body;

  const _OnboardingPage({
    required this.health,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TreeCanvas(health: health, treeType: TreeType.pine),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            body,
            style: const TextStyle(fontSize: 15, height: 1.6),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
