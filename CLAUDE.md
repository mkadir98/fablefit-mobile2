# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

FableFit is a Flutter-based virtual try-on clothing app that allows users to upload photos and virtually try on clothing items using simulated machine learning. The app uses local storage for persistence and image overlay techniques to simulate the try-on functionality.

## Common Development Commands

### Running the App
```bash
flutter run
```

### Build Commands
```bash
# Build for Android
flutter build apk
flutter build appbundle

# Build for iOS (macOS only)
flutter build ios

# Build for Web
flutter build web
```

### Testing and Analysis
```bash
# Run lint checks
flutter analyze

# Format code
dart format .

# Run tests (when implemented)
flutter test
```

### Dependencies Management
```bash
# Install dependencies
flutter pub get

# Upgrade dependencies
flutter pub upgrade
```

## Architecture

The app follows a clean architecture pattern with separation of concerns:

- **Models** (`lib/models/`): Data structures for UserPhoto, ClothingItem, TryOnResult, and UserProfile
- **Services** (`lib/services/`): Business logic layer handling storage, image processing, and try-on simulation
- **Screens** (`lib/screens/`): Main UI screens (Home, Try-On, Wardrobe, History, Profile)
- **Widgets** (`lib/widgets/`): Reusable UI components
- **Theme** (`lib/theme.dart`): Material 3 theme configuration with light and dark mode support

### Key Services

1. **StorageService** (`lib/services/storage_service.dart`): Handles all data persistence using SharedPreferences
   - Manages UserPhotos, ClothingItems, TryOnResults, and UserProfile
   - Includes sample data initialization

2. **ImageService** (`lib/services/image_service.dart`): Handles image capture and selection using image_picker
   - Camera and gallery integration

3. **TryOnService** (`lib/services/try_on_service.dart`): Simulates the virtual try-on functionality
   - Currently uses placeholder logic for ML simulation

### Navigation Structure

The app uses bottom navigation with 5 main screens:
- Home (index 0)
- Try-On Studio (index 1)
- Wardrobe (index 2)
- History (index 3)
- Profile (index 4)

Navigation is managed by NavigationWrapper widget.

## Important Implementation Details

- The app is designed to work offline with local storage
- Virtual try-on is simulated (not using actual ML) to demonstrate the concept
- Sample clothing items are initialized on first run with placeholder images
- All user data is stored locally using SharedPreferences
- The app supports both light and dark themes

## Platform-Specific Configurations

- Android: Minimum SDK version needs to be checked in `android/app/build.gradle`
- iOS: Configured for Swift with standard Runner setup
- Web: Standard Flutter web configuration with PWA support

## Package Dependencies

Main packages used:
- `image_picker`: For camera and gallery access
- `shared_preferences`: For local data persistence
- `path_provider`: For file system access
- `google_fonts`: For typography
- `flutter_lints`: For code quality

## Development Workflow

When implementing new features:
1. Add data models in `lib/models/`
2. Implement storage methods in `StorageService`
3. Create business logic in appropriate service files
4. Build UI screens and widgets
5. Ensure proper error handling for image operations
6. Test on both Android and iOS platforms