Flutter Tic-Tac-Toe Game
A modern, feature-rich Tic-Tac-Toe application built with Flutter. This project goes beyond the basic game, offering a complete and polished user experience with multiple game modes, dynamic theming, and engaging animations. It serves as an excellent showcase of Flutter development skills.

✨ Features
This application is packed with features that make it a complete and enjoyable game:

Dual Game Modes:

👤 Two Player: Play the classic game with a friend on the same device.

🤖 Vs. Computer: Challenge a smart AI opponent that can block wins and make strategic moves.

Dynamic Theming:

☀️ Light & 🌙 Dark Mode: Seamlessly switch between a clean light theme and a sleek dark theme.

Intuitive Toggle: A simple sun/moon icon in the app bar allows for easy theme changes.

Engaging Gameplay & UI:

Win/Draw Detection: The app automatically detects and announces when a player wins or the game is a draw.

Score Tracking: A persistent score is kept for both 'X' and 'O' throughout the session.

Confetti Animation: A fun, colorful confetti explosion celebrates every victory.

Undo Move: Players can take back their last move (or the last two moves in AI mode).

Haptic Feedback: Subtle vibrations on moves and wins provide a satisfying tactile response.

Polished & Professional Code:

Clean Architecture: The code is logically separated into different files and directories (screens, widgets, models) for better maintainability and scalability.

State Management: The app demonstrates lifting state up for managing app-wide concerns like theme changes.

📂 Project Structure
The project is organized into a clean and maintainable multi-file structure:

lib/
├── main.dart             # App entry point, theme definitions, and state management for the theme.
├── models/               # Data models for the application.
│   ├── game_mode.dart
│   └── particle.dart
├── painters/             # Custom painters for animations.
│   └── particle_painter.dart
├── screens/              # Main screen widgets that hold primary state.
│   └── game_screen.dart
└── widgets/              # Reusable UI components.
    └── game_mode_selector.dart

🚀 Getting Started
To get a local copy up and running, follow these simple steps.

Prerequisites
You must have the Flutter SDK installed on your machine.

Installation
Clone the repo:

git clone [https://github.com/your_username/tic_tac_toe.git](https://github.com/your_username/tic_tac_toe.git)

Navigate to the project directory:

cd tic_tac_toe

Install dependencies:
This project uses the google_fonts package. Make sure it's listed in your pubspec.yaml file:

dependencies:
  flutter:
    sdk: flutter
  google_fonts: ^6.2.1 # or latest version

Then, run the command to fetch the packages:

flutter pub get

Run the app:

flutter run

This README should give anyone who finds your project a great first impression!
