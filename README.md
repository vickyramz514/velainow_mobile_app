# VelaiNow mobile

Flutter UI for VelaiNow's worker and employer journeys. The 54 design screens include sign-in, search, application tracking, interviews, offers, job posting, hiring, account settings, driver onboarding, and moderation.

## Run locally

With Flutter 3.50 or newer on your PATH, choose an available device.

```sh
flutter pub get
flutter run
```

For a browser preview, use `flutter run -d chrome`. In a debug build, the grid icon on the welcome screen opens the full design gallery. To include the gallery in a release preview, pass `--dart-define=VELAINOW_SCREEN_GALLERY=true`.

## Demo mode

Use the prefilled mobile number and OTP `482610` to explore either workspace. Job search, saved jobs, application submissions, fields, and language preference use local sample state for the current session. Employer, driver, and admin screens demonstrate the intended UI with sample data. Demo flows use bundled assets and sample data without calling the Django API. Live authentication, persistent data, and localization are separate integration work.

## Check the project

```sh
flutter analyze
flutter test
```
