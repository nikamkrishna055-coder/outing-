# AgreeGo mobile

Flutter client for group planning. The product and UI specifications are in
`docs/AgreeGo_Mobile_Architecture.md` and `docs/AgreeGo_UI_Design.md`.

## Run the mobile app

```sh
flutter pub get
flutter run
```

Sign in with an email address and password, or create an account from the login
screen. Enable the **Email/Password** provider in Firebase Authentication for
the shared AgreeGo Firebase project before signing in.

The current client includes onboarding, group and invite screens, event input,
ideas, ranked voting, recommendations, what-if, WhatsApp import review, plan
locking, RSVP, UPI launch, payments, sharing, Activity, Profile, and Settings.
`flutter analyze --no-pub` and `flutter test --no-pub` check the client.

## Data services

The app uses Firebase Authentication with email and password, and
`FirebaseAppRepository` reads and writes app data through Cloud Firestore.
Platform options are generated in `lib/firebase_options.dart` for the
`codeastra-927b0` Firebase project. Install the matching Firestore rules and
indexes from the web project before using the app with production data.

Invite redemption, recommendation/decision-engine operations, chat parsing,
plan locking, payment administration, notifications, and account cleanup are
server-owned in the schema. They call Firebase Cloud Functions and require the
corresponding functions to be deployed; unavailable functions return an error
instead of demo results. UPI payment still opens an external payment app.
