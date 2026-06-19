# 🤖 Pip Story Quiz — Flutter Internship Assignment

An interactive, child-friendly Flutter app where kids listen to a story about **Pip the Robot** narrated by the device's TTS engine, then answer a quiz question about the story. Correct answers trigger a confetti celebration. Wrong answers shake the card and use haptic feedback.

---

## 📱 Screenshots

> Run the app on an Android emulator or device to see it in action.

---

## 🚀 Setup Steps

### Prerequisites
- Flutter SDK `>=3.0.0`
- Android Studio or VS Code with Flutter extension
- Android device or emulator (API 21+)

### Steps

```bash
# 1. Clone or download the project
git clone <repo-url>
cd pip_story_quiz

# 2. Install dependencies
flutter pub get

# 3. Run on Android
flutter run
```

> **Note:** `flutter_tts` requires the Android device to have a TTS engine installed (Google TTS works out of the box on most Android devices).

---

## 🗂️ Architecture & Folder Structure

```
lib/
├── main.dart                  # App entry point, MaterialApp + Provider setup
├── models/
│   └── quiz_model.dart        # Data class for quiz (question, options, answer)
├── providers/
│   └── story_provider.dart    # Central state management using ChangeNotifier
├── screens/
│   └── home_screen.dart       # Main screen composing all widgets
├── widgets/
│   ├── buddy_card.dart        # Animated robot buddy (reacts to state)
│   ├── story_card.dart        # Story text card with speaking indicator
│   ├── quiz_card.dart         # Quiz with options + shake animation
│   └── primary_button.dart    # Reusable CTA button
├── services/
│   └── tts_service.dart       # Wrapper around flutter_tts
└── utils/
    └── app_colors.dart        # App-wide color constants
```

---

## 🧠 State Management

The app uses **Provider** with a single `ChangeNotifier` called `StoryProvider`.

### States (enum `StoryState`)

| State       | Description                                      |
|-------------|--------------------------------------------------|
| `idle`      | App just launched, nothing has happened yet      |
| `loading`   | Brief delay before TTS starts (shows spinner)    |
| `speaking`  | TTS is actively narrating the story              |
| `completed` | Narration finished, quiz is now visible          |
| `success`   | User selected the correct answer                 |
| `error`     | TTS engine failed to initialise or speak         |

### Why a single provider?
The story and quiz are tightly coupled — the quiz only appears after the story finishes, and the buddy reacts to both. A single `StoryProvider` keeps this logic in one place and avoids prop-drilling across widgets.

### Widget Rebuild Strategy
- `Consumer<StoryProvider>` is used **only inside widgets that actually need to react** to state (BuddyCard, StoryCard, QuizCard, action button).
- Structural layout widgets (`_Header`, `_BackgroundDecor`) are kept out of Consumer to avoid unnecessary rebuilds.
- `context.read<StoryProvider>()` is used for one-time actions (e.g., button taps) to avoid subscribing unnecessarily.

---

## 📊 Data-Driven Quiz

The quiz data is defined as a JSON-like `Map` and parsed through `QuizModel.fromJson()`:

```dart
final QuizModel quiz = QuizModel.fromJson({
  "question": "What colour was Pip the Robot's lost gear?",
  "options": ["Red", "Green", "Blue", "Yellow"],
  "answer": "Blue"
});
```

`QuizModel` is a simple data class with a `fromJson` factory constructor. The quiz card renders options dynamically using `quiz.options.map(...)`, so swapping in a different JSON payload (from an API or local file) would work without changing any UI code.

To extend this to multiple questions, you would:
1. Change the data source to a `List<QuizModel>`
2. Add a `currentIndex` field to `StoryProvider`
3. Cycle through questions after each correct answer

---

## ⚡ Performance Optimizations

- **`const` constructors** used throughout for widgets that don't need to rebuild (e.g., `_Header`, `AppColors`, `PrimaryButton` when static).
- **`Consumer` scoped tightly** — only the parts of the UI that change are wrapped in Consumer, not entire screen sections.
- **`AnimatedSwitcher`** used for buddy label transitions instead of rebuilding the whole widget tree.
- **`AnimatedContainer` and `AnimatedDefaultTextStyle`** for smooth property transitions without manual animation controllers where possible.
- **`IgnorePointer`** on the background decorative painter so hit-testing skips it entirely.
- **`shouldRepaint` returns `false`** on static `CustomPainter` instances (background circles, robot face when state hasn't changed).

---

## 🗄️ Caching Strategy Discussion

This app uses **in-memory state only** since the story and quiz data are hardcoded. For a production version with dynamic content:

### What to cache
| Data              | Strategy                                           |
|-------------------|----------------------------------------------------|
| Quiz JSON         | `shared_preferences` for last-fetched data         |
| Story text        | Cache in-memory inside Provider for session        |
| TTS audio output  | Not natively supported by `flutter_tts`; would need a server-side TTS API that returns audio files, which can be cached locally using `path_provider` |

### Cache invalidation
A simple `timestamp` field alongside cached data lets the app decide whether to re-fetch. For an educational app, daily invalidation is usually sufficient.

---

## 🤖 AI Usage

**GitHub Copilot** was used during development for:
- Boilerplate reduction (e.g., `AnimationController` lifecycle setup)
- Suggesting the `TweenSequence` values for the shake animation

All architectural decisions, state design, widget composition, and UI layout were done manually. The `_RobotPainter` custom painter was written by hand to avoid adding an SVG or image asset dependency.

---

## 📦 Dependencies

| Package         | Version  | Purpose                              |
|-----------------|----------|--------------------------------------|
| `provider`      | ^6.1.2   | State management                     |
| `flutter_tts`   | ^4.0.2   | Text-to-speech narration             |
| `confetti`      | ^0.7.0   | Celebration animation on correct answer |
| `google_fonts`  | ^6.2.1   | Poppins font                         |

---

## ✅ Checklist

- [x] Provider state management with named states
- [x] TTS narration via `flutter_tts`
- [x] Quiz hidden until narration completes
- [x] Fade + slide animation when quiz appears
- [x] Shake animation + haptic on wrong answer
- [x] Confetti on correct answer
- [x] Buddy robot reacts to app state
- [x] Error handling with SnackBar retry
- [x] Data-driven quiz via `QuizModel.fromJson`
- [x] Clean folder structure
- [x] Child-friendly UI with Poppins font
- [x] `const` widgets and scoped `Consumer` for performance
