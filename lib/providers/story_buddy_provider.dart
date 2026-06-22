import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../models/quiz_model.dart';

enum BuddyState {
  idle, // initial screen, "Read Me a Story" button visible
  loading, // TTS engine preparing / fetching audio
  playing, // narration in progress
  ttsFailed, // TTS could not start — show retry, don't crash
  quizVisible, // narration finished, quiz revealed
  wrongAnswer, // user picked incorrectly — shake + retry
  success, // user picked correctly — confetti + success state
}

class StoryBuddyProvider extends ChangeNotifier {
  final FlutterTts _flutterTts = FlutterTts();

  BuddyState _state = BuddyState.idle;
  BuddyState get state => _state;

  late final QuizModel quiz;

  StoryBuddyProvider() {
    quiz = QuizModel.fromJson(mockQuizJson);
    _initTts();
  }

  void _initTts() {
    _flutterTts.setCompletionHandler(() {
      _setState(BuddyState.quizVisible);
    });

    _flutterTts.setErrorHandler((msg) {
      _setState(BuddyState.ttsFailed);
    });

    _flutterTts.setStartHandler(() {
      _setState(BuddyState.playing);
    });
  }

  void _setState(BuddyState newState) {
    _state = newState;
    notifyListeners();
  }

  Future<void> readStory() async {
    _setState(BuddyState.loading);
    try {
      await _flutterTts.setLanguage("en-US");
      await _flutterTts.setSpeechRate(0.45); // slower, kid-friendly pace
      await _flutterTts.setPitch(1.1); // slightly higher, friendlier tone

      final result = await _flutterTts.speak(storyText);

      if (result != 1) {
        _setState(BuddyState.ttsFailed);
      }
    } catch (e) {
      _setState(BuddyState.ttsFailed);
    }
  }

  void retryAfterFailure() {
    _setState(BuddyState.idle);
  }

  void submitAnswer(String selected) {
    if (quiz.isCorrect(selected)) {
      _setState(BuddyState.success);
    } else {
      _setState(BuddyState.wrongAnswer);
    }
  }

  void retryQuiz() {
    _setState(BuddyState.quizVisible);
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }
}
