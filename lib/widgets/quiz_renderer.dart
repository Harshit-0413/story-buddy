import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/quiz_model.dart';
import '../providers/story_buddy_provider.dart';

/// Renders the quiz purely from the QuizModel's `options` list.
/// Whether `options` has 3, 4, 5, or N entries, this widget adapts —
/// it never assumes a fixed count, never hardcodes option widgets.
class QuizRenderer extends StatefulWidget {
  final QuizModel quiz;
  const QuizRenderer({super.key, required this.quiz});

  @override
  State<QuizRenderer> createState() => _QuizRendererState();
}

class _QuizRendererState extends State<QuizRenderer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shakeController;
  late final Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 24)
        .chain(CurveTween(curve: Curves.elasticIn))
        .animate(_shakeController);
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _triggerShake() {
    _shakeController.forward(from: 0).then((_) => _shakeController.reverse());
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StoryBuddyProvider>();
    final isWrong = provider.state == BuddyState.wrongAnswer;

    if (isWrong) {
      // Trigger shake once per wrong-answer event, after the frame builds.
      WidgetsBinding.instance.addPostFrameCallback((_) => _triggerShake());
    }

    return AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (context, child) {
        final offset = isWrong
            ? (_shakeAnimation.value *
                (((_shakeController.value * 10).floor() % 2 == 0) ? 1 : -1))
            : 0.0;
        return Transform.translate(offset: Offset(offset, 0), child: child);
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.quiz.question,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF4A3F8C),
              ),
            ),
            const SizedBox(height: 18),
            // Dynamically built — works for any length of options list.
            ...widget.quiz.options.map(
              (option) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: _OptionButton(
                  label: option,
                  onTap: () => provider.submitAnswer(option),
                ),
              ),
            ),
            if (isWrong) ...[
              const SizedBox(height: 8),
              const Text(
                "Not quite — try again! 💪",
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Colors.orange, fontWeight: FontWeight.w600),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _OptionButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _OptionButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFFFD166),
        foregroundColor: const Color(0xFF4A3F8C),
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        elevation: 2,
      ),
      child: Text(label),
    );
  }
}
