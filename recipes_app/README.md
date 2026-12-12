# Recipes App - Flutter Final Project

Recipes app using the free TheMealDB API (no API key needed).

## How to run

```bash
flutter create recipes_app      # creates android/ios/web folders
cd recipes_app
# copy `lib/` and `pubspec.yaml` from this project over the generated ones
flutter pub get
flutter run
```

Android only: make sure this line exists in
`android/app/src/main/AndroidManifest.xml` (above `<application>`):

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

## Requirements checklist

| Requirement | Where |
|---|---|
| 4 screens | splash_screen, home_screen, details_screen, favorites_screen |
| Scaffold + AppBar | all screens |
| Row, Column, Stack, Container, Padding, Card | meal_card.dart, details_screen.dart |
| GridView / ListView | home_screen, favorites_screen, category_chips |
| Form + validation | search field in home_screen.dart |
| Button that changes the screen | favorite heart (details_screen.dart) |
| StatefulWidget + setState | home, details, main_shell, splash |
| Named routes + passing data | main.dart, Navigator.pushNamed(... arguments: meal) |
| BottomNavigationBar | main_shell.dart |
| AlertDialog / SnackBar | favorites_screen.dart / details_screen.dart |
| http + fromJson | services/meal_service.dart, models/meal.dart |
| FutureBuilder + loading + Retry | home_screen.dart, details_screen.dart, widgets/error_view.dart |
| Implicit animations | AnimatedContainer (chips), AnimatedSwitcher (heart), AnimatedOpacity (details) |
| Hero animation | meal_card.dart -> details_screen.dart |
| Explicit animation (bonus) | splash_screen.dart (AnimationController) |
| Folder structure | screens / models / services / widgets / theme |
