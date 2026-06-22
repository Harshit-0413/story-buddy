## Overview

Story Buddy is a Flutter application built for the Peblo Flutter Developer Intern Challenge. The app presents an AI Buddy character that narrates a short story using Text-to-Speech (TTS) and then engages the user with an interactive quiz based on the story content.

The application focuses on smooth animations, lightweight architecture, and reliable performance on mid-range Android devices.

## Features

* AI Buddy story narration using native Text-to-Speech
* Automatic transition from story playback to quiz
* Data-driven quiz rendering
* Animated quiz reveal
* Confetti success celebration
* Error handling and retry states
* Optimized for mid-range Android devices
* Provider-based state management

## Screenshots

### Home Screen

![Home Screen](screenshots/home_screen.png.jpeg)

### Story Narration

![Story Screen](screenshots/story_screen.png.jpeg)

### Quiz Interaction

![Quiz Screen](screenshots/quiz_screen.png.jpeg)

### Success State

![Success Screen](screenshots/success_screen.png.jpeg)

## Performance Profiling

### Frame Timing Analysis

![Performance Profile 1](screenshots/performance_profile_1.png)

![Performance Profile 2](screenshots/performance_profile_2.png)

Profiling was performed using Flutter DevTools in Profile Mode on a physical Android device. Frame render times remained consistently below the 16ms threshold required for 60 FPS rendering, resulting in smooth animations during quiz transitions and confetti effects.

---

## Getting Started

### Requirements

* Flutter 3.38+
* Dart 3.x
* Android Studio / VS Code
* Android device or emulator

### Installation
```bash
flutter pub get
flutter run
```

### Run Tests
```bash
flutter analyze
flutter test
```

## Project Structure

```text
lib/
├── models/
├── providers/
├── screens/
├── widgets/
└── main.dart
```
---
## Framework Choice

**Flutter (Dart)** - chosen because the primary target is mid-range Android 
devices (~3GB RAM), where Flutter's compiled Dart code and its own rendering 
engine give consistent 60fps performance without depending on platform UI 
thread scheduling. Provider was used for state management: it's lightweight, 
has zero code-generation overhead, and is sufficient for a single-screen 
feature with a linear state machine. BLoC would have been over-engineered 
here; Riverpod was considered but Provider keeps the dependency footprint 
smaller, which matters on modest hardware.

---

## Audio → Quiz Transition

The app uses a `BuddyState` enum to model the full lifecycle:

idle → loading → playing → quizVisible → wrongAnswer → success

`flutter_tts` exposes a `setCompletionHandler` callback that fires when 
narration finishes. Inside that callback, the provider transitions state 
to `BuddyState.quizVisible`. The `HomeScreen` consumer rebuilds and 
animates the quiz card in using an `AnimatedSwitcher`, so the reveal 
feels smooth rather than an abrupt swap. No timers or polling — the 
transition is driven entirely by the TTS completion event.

---

## Data-Driven Quiz Renderer

The quiz is never hardcoded. `QuizRenderer` accepts a `QuizModel` object 
and builds the options list dynamically:

```dart
ListView.builder(
  itemCount: quiz.options.length,
  itemBuilder: (_, i) => OptionButton(text: quiz.options[i]),
)
```

This means the same renderer handles 3, 4, or 5 options without any 
code changes — it just iterates whatever the JSON provides. The correct 
answer is also read from the model at runtime (`quiz.answer`), not 
matched against a hardcoded string. Swapping in a different question 
from the backend requires zero UI changes.

---

## Caching Approach

The app uses the device's native TTS engine (`flutter_tts`) with no 
network calls, so there is no remote audio to cache. The story text is 
a compile-time constant - no fetch required. If the product were to 
move to a remote TTS API (e.g. ElevenLabs), the caching strategy would 
be: hash the input text → check local file cache (`path_provider` + 
`dart:io`) → serve cached audio if present, otherwise fetch, play, and 
write to cache. This would make repeat listens instant and keep the app 
functional in low-connectivity conditions.

---

## Audio Loading & Failure States

Three explicit states are handled in `_buildActionArea`:

- **`BuddyState.loading`** — shown immediately on button tap, before TTS 
  initialises. Displays a `CircularProgressIndicator` + "Getting the 
  story ready..." so the screen never looks frozen.
- **`BuddyState.playing`** — shown once narration begins. Speaker icon + 
  "Reading the story..." with the buddy emoji switching to 😊.
- **`BuddyState.ttsFailed`** — if `flutter_tts` throws or the engine is 
  unavailable, the provider catches the error and transitions to this 
  state. The buddy emoji switches to 😕 and the UI shows "Oops! I 
  couldn't read the story right now 😕" with a "Try Again" button that 
  re-invokes `readStory()`. The app never hangs or crashes.

Native TTS was chosen deliberately over a network API to eliminate 
connectivity as a failure surface — critical for the mid-range India 
target demographic where network reliability varies.

---

## Performance Profiling

Profiled in Flutter DevTools (Performance tab) on a physical mid-range 
Android device (CPH2487).

**What was measured:** Frame render times during the confetti animation 
and the quiz reveal transition — the two heaviest UI moments.

**Before:** The confetti widget was being rebuilt on every frame inside 
the main `Consumer` subtree, causing unnecessary re-renders of the 
story card and buddy character on each confetti tick.

**Fix:** Moved `ConfettiWidget` outside the `Consumer` into the parent 
`Stack`, so confetti renders independently. The `Consumer` now only 
rebuilds the content column. This dropped frame build times during 
confetti from occasional 18–22ms spikes to a consistent sub-8ms.

**Result:** Animations run at a stable ~60fps on device.

---

## Lightweight Optimisation for Mid-Range Android

- Native TTS - no network calls, no audio file downloads, no external 
  SDK overhead.
- Provider over BLoC/Riverpod — minimal dependency weight.
- No heavy image assets — buddy character is an emoji rendered as `Text`, 
  so zero image decoding cost.
- `ConfettiWidget` isolated outside the consumer tree to avoid full 
  subtree rebuilds during animation.
- `const` constructors used throughout static widgets (`_buildStoryCard`, 
  button labels, text styles) to prevent unnecessary widget allocations.
- `SingleChildScrollView` instead of a `ListView` — avoids the overhead 
  of a sliver delegate for a single-screen layout.

---

## AI Usage & Judgment

I used AI assistance during development for the following:

- Drafting the initial `BuddyState` enum structure and suggesting the 
  `setCompletionHandler` approach for the audio→quiz transition.
- Suggesting the `AnimatedSwitcher` for the quiz reveal animation.

**One suggestion I rejected:** The AI recommended using a `StreamController` 
to broadcast TTS state changes across the widget tree. I rejected this 
because the state machine is simple and linear — a `StreamController` 
would add complexity and a potential resource leak (streams need explicit 
disposal). `ChangeNotifier` with `notifyListeners()` is cleaner and 
sufficient here.

**What didn't work:** Initially I called `_tts.speak()` directly in 
`initState` as a test, but it fired before the TTS engine had initialised, 
causing a silent failure. Fixed by awaiting `_tts.awaitSpeakCompletion(true)` 
and initialising the engine in the provider constructor before exposing 
`readStory()` to the UI.
