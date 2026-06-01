# TODO

## Splash Screen Update

- [ ] Replace `lib/models/screens/splash_screen.dart` implementation with the Arunika-style splash provided by user (network background + shimmer logo + glow pulse + loading bar + fade-in).
- [ ] Ensure it still navigates to `OnboardingScreen` after loading completes.
- [ ] Align colors/typography with existing project styles (`AppColors` / `AppTheme` / GoogleFonts.inter). Avoid hardcoded font families where possible.
- [ ] Keep good lifecycle handling (dispose controllers, mounted checks).
- [ ] Run `flutter analyze` (and optionally `flutter test`) to verify no lint/build errors.
