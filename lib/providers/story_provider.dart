import 'package:flutter/material.dart';
import '../models/quiz_model.dart';
import '../services/tts_service.dart';

enum StoryState { idle, loading, speaking, completed, success, error }

class StoryProvider extends ChangeNotifier {
  StoryState _state = StoryState.idle;
  bool _showQuiz = false;
  String? _selectedAnswer;
  bool _isWrongAnswer = false;

  StoryState get state => _state;
  bool get showQuiz => _showQuiz;
  String? get selectedAnswer => _selectedAnswer;
  bool get isWrongAnswer => _isWrongAnswer;

  final TtsService _ttsService = TtsService();

  final String storyText =
      'Once upon a time, a clever little robot named Pip lost his shiny blue gear in the Whispering Woods. '
      'Pip searched high and low, asking the talking trees and the giggling fireflies for help. '
      'Finally, a friendly owl spotted the glimmering blue gear at the top of the tallest oak tree. '
      'Pip climbed up carefully, found the gear, and snapped it back into place. '
      'The little robot danced with joy as lights blinked happily all the way home.';

  final QuizModel quiz = QuizModel.fromJson({
    'question': "What colour was Pip the Robot's lost gear?",
    'options': ['Red', 'Green', 'Blue', 'Yellow'],
    'answer': 'Blue',
  });

  Future<void> readStory(BuildContext context) async {
    _state = StoryState.loading;
    _showQuiz = false;
    _selectedAnswer = null;
    _isWrongAnswer = false;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 800));

    try {
      await _ttsService.init();
      _state = StoryState.speaking;
      notifyListeners();

      await _ttsService.speak(storyText, onComplete: () {
        _state = StoryState.completed;
        _showQuiz = true;
        notifyListeners();
      });
    } catch (e) {
      _state = StoryState.error;
      notifyListeners();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Oops! Could not read the story. Tap retry!'),
            action: SnackBarAction(
              label: 'Retry',
              onPressed: () => readStory(context),
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  void checkAnswer(String selected) {
    _selectedAnswer = selected;
    if (selected == quiz.answer) {
      _state = StoryState.success;
      _isWrongAnswer = false;
    } else {
      _isWrongAnswer = true;
    }
    notifyListeners();
  }

  void resetWrongState() {
    _isWrongAnswer = false;
    notifyListeners();
  }

  void resetAll() {
    _state = StoryState.idle;
    _showQuiz = false;
    _selectedAnswer = null;
    _isWrongAnswer = false;
    _ttsService.stop();
    notifyListeners();
  }

  @override
  void dispose() {
    _ttsService.dispose();
    super.dispose();
  }
}
