---
description: Repository Information Overview
alwaysApply: true
---

# FitFlow App Information

## Summary
FitFlow ist eine moderne 7-Minuten-Trainings-App, entwickelt mit Flutter für iOS und Android. Die App bietet eine Offline-First-Architektur, Unterstützung für den Dunkelmodus und animierte Trainingsanleitungen mit Lottie-Animationen. Die Anwendung folgt einer Clean-Architecture mit separaten Schichten für Präsentation, Domain und Daten.

## Structure
- **lib/**: Kern-Anwendungscode in Clean-Architecture organisiert
  - **core/**: Gemeinsame Utilities, Services und Theme-Konfiguration
  - **data/**: Datenquellen, Repository-Implementierungen und Modelle
  - **domain/**: Geschäftslogik, Entitäten und Repository-Interfaces
  - **presentation/**: UI-Komponenten, Seiten und Widgets
- **assets/**: Statische Ressourcen wie Bilder, Icons und Datendateien
- **lotties/**: Lottie-Animationsdateien für Trainingsanleitungen
- **android/**: Android-plattformspezifischer Code
- **ios/**: iOS-plattformspezifischer Code
- **web/**: Web-Plattformkonfiguration

## Language & Runtime
**Sprache**: Dart
**Version**: SDK >=3.0.0 <4.0.0
**Framework**: Flutter
**Paketmanager**: pub (Dart-Paketmanager)

## Dependencies
**Hauptabhängigkeiten**:
- flutter_bloc: ^8.1.3 (State Management)
- equatable: ^2.0.5 (Wertgleichheit)
- hive: ^2.2.3 (Lokaler Speicher)
- hive_flutter: ^1.1.0 (Flutter-Integration für Hive)
- lottie: ^2.7.0 (Animationsrendering)
- get_it: ^7.6.4 (Dependency Injection)
- intl: ^0.18.1 (Internationalisierung)

**Entwicklungsabhängigkeiten**:
- flutter_test (Test-Framework)

## Build & Installation
```bash
# Abhängigkeiten installieren
flutter pub get

# Anwendung im Debug-Modus ausführen
flutter run

# Für Android bauen
flutter build apk

# Für iOS bauen
flutter build ios

# Für Web bauen
flutter build web
```

## Firebase Integration
**Projekt**: fitness-1a139
**Konfiguration**: 
- iOS: GoogleService-Info.plist in ios/Runner/
- Web: Firebase-Hosting für Web-Deployment konfiguriert

## Application Structure
**Architektur**: Clean Architecture mit BLoC-Pattern
**State Management**: flutter_bloc
**Lokaler Speicher**: Hive-Datenbank
**Einstiegspunkt**: lib/main.dart
**Hauptkomponenten**:
- Settings-Service für App-Konfiguration
- Theme-Management mit Hell-/Dunkelmodus-Unterstützung
- Dependency Injection mit get_it
- Offline-First-Datenpersistenz mit Hive