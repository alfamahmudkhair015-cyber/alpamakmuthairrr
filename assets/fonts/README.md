# Font Assets

This directory should contain all custom font files for the DesaGo application.

## Required Fonts

### Poppins Font

As specified in `pubspec.yaml`, the following Poppins font files are required:

- `Poppins-Regular.ttf` - Regular weight (400)
- `Poppins-Bold.ttf` - Bold weight (700)
- `Poppins-Light.ttf` - Light weight (300)

These fonts can be downloaded from:

- Google Fonts: https://fonts.google.com/specimen/Poppins
- Font files should be placed in this directory

## Installation Steps

1. Download the required font files from Google Fonts
2. Place them in this directory
3. Run `flutter pub get` to update the app

## Font Usage in Code

Fonts are primarily used through the `google_fonts` package which handles the font loading automatically. Poppins is also configured as the default font family in `main.dart`.
