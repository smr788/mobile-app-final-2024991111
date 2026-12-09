# Recipe Explorer

Recipe Explorer is a simple Flutter mobile application
for discovering cooking recipes from around the world.

## Features

- Browse food categories
- Search recipes by name
- View ingredients and measurements
- Read cooking instructions
- Watch YouTube cooking tutorials
- Save favorite recipes
- Discover random recipes using Surprise Me
- Loading and error handling

## Technologies Used

- Flutter and Dart
- TheMealDB REST API
- HTTP
- Shared Preferences
- URL Launcher
- Git and GitHub

## Project Structure

    lib/
    ├── models/
    ├── screens/
    ├── services/
    ├── theme/
    ├── widgets/
    └── main.dart

    test/
    assets/

## Installation

    git clone https://github.com/smr788/mobile-app-final-2024991111.git
    cd mobile-app-final-2024991111
    flutter pub get
    flutter run

## Testing

    flutter analyze
    flutter test

The project contains 49 automated tests covering
data models, API services and application features.

## Limitations

- Internet access is required to fetch new recipes.
- Favorite recipes are stored locally.
- Recipe availability depends on the external API.

## API Source

https://www.themealdb.com/

## Conclusion

This project demonstrates Flutter mobile application
development, REST API integration, reusable widgets,
local storage and automated testing.

Developed as a university mobile application final project.
