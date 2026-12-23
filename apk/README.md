# Hobby Hunt

## App Name

**Hobby Hunt**

## Description

Hobby Hunt is an offline-friendly Flutter application that helps users discover and try new hobbies without pressure or expensive equipment. It provides short 7-day beginner challenges for **Drawing, Mandala Art, and Makeup Artist**. Users can select a hobby, view simple starter items, complete one small activity each day, track their mood, create artwork in interactive studios, save it to a gallery, and use quizzes to find a hobby that matches their interest.

## 5 Features

1. **7-Day Hobby Challenges**
   - Step-by-step beginner activities for Drawing, Mandala Art, and Makeup Artist.
   - Day-wise checkboxes and progress tracking for each hobby.

2. **Interactive Creative Studios**
   - Drawing Studio for freehand sketches.
   - Mandala Studio for choosing and colouring mandala designs.
   - Makeup Studio for trying lipstick, eye, and blush colours.

3. **Personal Artwork Gallery and Profiles**
   - Saves drawings, mandalas, and makeup looks in separate user profiles.
   - Allows switching profiles and managing each person's artwork independently.

4. **Vibe and Hobby Quizzes**
   - Matches users with a hobby through a short preference quiz.
   - Provides hobby-specific experience quizzes after trying an activity.

5. **Mood Journal and Progress Tracking**
   - Records before-and-after moods and daily reflections.
   - Displays completed days, saved artworks, quiz results, happy moments, and the hobby that makes the user feel best.

## Sequence of Coding

1. Created the Flutter project and configured Android and Web support.
2. Added the app entry point and initialized `SharedPreferences`.
3. Designed the main application theme and light/dark mode.
4. Created data models for hobbies, challenge days, quizzes, profiles, drawings, and mood entries.
5. Added hobby data for Drawing, Mandala Art, and Makeup Artist.
6. Built the reusable six-tab application shell: Home, Hobbies, Gallery, Journal, Quiz, and Progress.
7. Developed the home page and hobby detail screens.
8. Implemented the 7-day challenges and starter-item checklists.
9. Built the Drawing, Mandala, and Makeup studios.
10. Added artwork saving, deletion, and profile-based galleries.
11. Added personality-based and hobby-specific quizzes.
12. Implemented mood check-ins, mood history, and feel-good scoring.
13. Added progress summaries and profile switching.
14. Stored application data locally and tested the complete Flutter workflow.
15. Built the release APK and placed it in this folder for distribution.

## Technical Aspect

- **Framework:** Flutter
- **Programming Language:** Dart
- **UI:** Material 3 widgets with custom cards, navigation, animations, and responsive layouts
- **State Management:** `ChangeNotifier` and `InheritedNotifier` through `AppScope`
- **Local Storage:** `shared_preferences`
- **Supported Platforms:** Android, Web, and the shared Flutter source
- **Main Architecture:**
  - `lib/screens/` contains application pages and user workflows.
  - `lib/widgets/` contains reusable UI components.
  - `lib/state/` manages application state and local persistence.
  - `lib/data/` contains hobby, challenge, and quiz data.
  - `lib/models/` defines typed data structures.
  - `lib/theme/` contains the application visual theme.
- **Data Storage:** Challenge completion, starter-item selection, quiz answers, mood records, dark mode, profiles, and saved artwork are stored locally on the device.
- **Network Requirement:** Core features work without an internet connection.
- **Release Version:** `1.0.0+1`

## Outcomes

- Helps beginners start a hobby without expensive purchases or prior experience.
- Converts hobbies into small, achievable daily activities.
- Builds confidence through visible progress and saved artworks.
- Helps users understand which hobby is suitable for their mood and interests.
- Provides a private, personal gallery for each user profile.
- Encourages creativity, calm, self-expression, and positive habit formation.

## End User KU Epadi Poi Seruthu

The end user can receive the app in the following ways:

1. Install the release APK directly on an Android phone.
2. Obtain the APK through a shared link, USB transfer, Google Drive, or a secure internal distribution channel.
3. Enable **Install unknown apps** only for the app or source used to install it.
4. Open the APK and tap **Install**.
5. Launch **Hobby Hunt** and begin with the Home page.
6. In the future, publish the signed APK or Android App Bundle to the Google Play Store for easier public installation and updates.

For a connected Android device or emulator, developers can also install a built APK:

```powershell
adb install -r <app_name>-1.0.0.apk
```

## Workflow

```text
Open the app
    |
    v
Home / Profile Selection
    |
    +--> Explore Hobbies
    |       |
    |       v
    |   View hobby details
    |       |
    |       +--> Open creative studio
    |       +--> Check starter items
    |       +--> Complete 7-day challenge
    |       |
    |       v
    |   Save artwork or record mood
    |
    +--> Take Vibe Quiz
    |       |
    |       v
    |   Receive a hobby match
    |
    +--> Open My Gallery
    +--> Open My Journal
    +--> View My Progress
```

## Feature Enhancement

Possible future improvements include:

- Add more hobbies such as gardening, cooking, photography, painting, and crafts.
- Add cloud backup and automatic account synchronization.
- Add AI-based hobby recommendations from interests and mood history.
- Add push reminders and daily challenge streaks.
- Add a badge and achievement system.
- Export artworks as images and share finished creations.
- Add video demonstrations and mentor-created beginner lessons.
- Add multiple languages, accessibility improvements, and voice guidance.
- Add parent or teacher progress dashboards.
- Add social challenges with privacy controls.
- Publish the app to the Google Play Store with production signing and secure update delivery.

## APK Build Guide

Run this command from the project source folder:

```powershell
cd ..\Source-Code
flutter pub get
flutter build apk --release
```

Copy the generated APK from:

```text
Source-Code\build\app\outputs\flutter-apk\app-release.apk
```

into this `apk` folder and rename it if required:

```powershell
Copy-Item ..\Source-Code\build\app\outputs\flutter-apk\app-release.apk .\<app_name>-1.0.0.apk
```

> **Note:** Release builds currently use the Flutter debug signing configuration. Configure a secure production keystore before publishing the app.
