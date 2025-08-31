# FitFlow App - Gemini Development Guide

## Project Overview

This is a Flutter-based fitness application named **FitFlow**, designed for modern 7-minute workouts with an offline-first approach. The app is built for both iOS and Android platforms.

**Core Technologies:**

*   **Framework:** Flutter
*   **State Management:** `flutter_bloc`
*   **Local Storage:** `hive`
*   **Dependency Injection:** `get_it`
*   **Animations:** `lottie`

**Architecture:**

The project follows a clean architecture, separating concerns into three main layers:

*   **Data:** Contains data sources (local storage) and repositories responsible for providing data to the domain layer.
*   **Domain:** Includes entities, repository interfaces, and use cases that encapsulate the business logic of the application.
*   **Presentation:** Consists of the UI components (pages, widgets) and the BLoCs that manage the state of the UI.

## Building and Running

### Prerequisites

*   Flutter SDK (version >=3.0.0 <4.0.0)
*   Dart SDK
*   An emulator or a physical device

### Running the App

1.  **Install dependencies:**
    ```bash
    flutter pub get
    ```
2.  **Run the app:**
    ```bash
    flutter run
    ```

### Building the App

*   **Android:**
    ```bash
    flutter build apk --release
    ```
*   **iOS:**
    ```bash
    flutter build ios --release
    ```

## Development Conventions

*   **State Management:** The app uses the `flutter_bloc` library for state management. BLoCs are used to manage the state of the UI and to separate the business logic from the presentation layer.
*   **Dependency Injection:** The `get_it` package is used for dependency injection. Dependencies are registered in the `lib/core/di/injection_container.dart` file and can be accessed from anywhere in the app.
*   **Local Storage:** The `hive` package is used for local storage. Data is stored in boxes, which are initialized at the startup of the application.
*   **Routing:** The app uses a `BottomNavigationBar` for the main navigation. The main pages are located in the `lib/presentation/pages` directory.
*   **Styling:** The app uses a custom theme with specific colors and text styles, which are defined in the `lib/core/theme` directory.
*   **Testing:** The project includes a `test` directory, but no tests have been implemented yet.

## Key Files

*   `pubspec.yaml`: Defines the project's dependencies, assets, and fonts.
*   `lib/main.dart`: The entry point of the application.
*   `lib/core/di/injection_container.dart`: The dependency injection container, where all the dependencies are registered.
*   `lib/presentation/pages/main/main_page.dart`: The main screen of the application, which contains the `BottomNavigationBar`.
*   `lib/presentation/pages/home/home_page.dart`: The home screen of the application, where the user can see the workouts.
*   `lib/presentation/pages/progress/progress_page.dart`: The progress screen, where the user can see their statistics.
*   `lib/presentation/pages/ich/ich_page.dart`: The user profile screen.
*   `lib/presentation/pages/settings/settings_page.dart`: The settings screen.
