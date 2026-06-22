import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import '../providers/story_buddy_provider.dart';
import '../widgets/quiz_renderer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF6E9),
      body: SafeArea(
        child: Consumer<StoryBuddyProvider>(
          builder: (context, provider, _) {
            // Fire confetti exactly once when success state is entered.
            if (provider.state == BuddyState.success &&
                !_confettiController.state.toString().contains("playing")) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _confettiController.play();
              });
            }

            return Stack(
              alignment: Alignment.topCenter,
              children: [
                SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                  child: Column(
                    children: [
                      _buildBuddyCharacter(provider.state),
                      const SizedBox(height: 24),
                      _buildStoryCard(),
                      const SizedBox(height: 24),
                      _buildActionArea(provider),
                      const SizedBox(height: 28),
                      if (provider.state == BuddyState.quizVisible ||
                          provider.state == BuddyState.wrongAnswer ||
                          provider.state == BuddyState.success)
                        provider.state == BuddyState.success
                            ? _buildSuccessCard()
                            : QuizRenderer(quiz: provider.quiz),
                    ],
                  ),
                ),
                ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirectionality: BlastDirectionality.explosive,
                  shouldLoop: false,
                  numberOfParticles: 24,
                  gravity: 0.3,
                  colors: const [
                    Color(0xFFFFD166),
                    Color(0xFF06D6A0),
                    Color(0xFFEF476F),
                    Color(0xFF118AB2),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBuddyCharacter(BuddyState state) {
    // Simple placeholder "AI Buddy" — per the brief, any cute
    // placeholder illustration is fine. Swaps expression based on state.
    final emoji = switch (state) {
      BuddyState.success => "🤩",
      BuddyState.wrongAnswer => "🤔",
      BuddyState.playing => "😊",
      BuddyState.ttsFailed => "😕",
      _ => "🙂",
    };
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 110,
      height: 110,
      decoration: BoxDecoration(
        color: const Color(0xFF8E7CFF),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF8E7CFF).withValues(alpha: 0.4),
            blurRadius: 16,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Center(
        child: Text(emoji, style: const TextStyle(fontSize: 48)),
      ),
    );
  }

  Widget _buildStoryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Text(
        "Once upon a time, a clever little robot named Pip lost his "
        "shiny blue gear in the Whispering Woods...",
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 17,
          height: 1.5,
          color: Color(0xFF4A3F8C),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildActionArea(StoryBuddyProvider provider) {
    switch (provider.state) {
      case BuddyState.loading:
        return const Column(
          children: [
            CircularProgressIndicator(color: Color(0xFF8E7CFF)),
            SizedBox(height: 8),
            Text("Getting the story ready...",
                style: TextStyle(color: Color(0xFF4A3F8C))),
          ],
        );
      case BuddyState.playing:
        return const Column(
          children: [
            Icon(Icons.volume_up_rounded, color: Color(0xFF8E7CFF), size: 32),
            SizedBox(height: 8),
            Text("Reading the story...",
                style: TextStyle(color: Color(0xFF4A3F8C))),
          ],
        );
      case BuddyState.ttsFailed:
        return Column(
          children: [
            const Text(
              "Oops! I couldn't read the story right now 😕",
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.redAccent, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            _buildReadButton(provider, label: "Try Again"),
          ],
        );
      case BuddyState.idle:
        return _buildReadButton(provider);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildReadButton(StoryBuddyProvider provider,
      {String label = "Read Me a Story"}) {
    return ElevatedButton.icon(
      onPressed: provider.readStory,
      icon: const Icon(Icons.auto_stories_rounded),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF8E7CFF),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        elevation: 3,
      ),
    );
  }

  Widget _buildSuccessCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF06D6A0),
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Column(
        children: [
          Text("🎉", style: TextStyle(fontSize: 48)),
          SizedBox(height: 8),
          Text(
            "You got it right!",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
