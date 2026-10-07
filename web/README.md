# Outing web

Outing uses the Firebase project configured in `lib/firebase.ts` for email/password authentication and Cloud Firestore.

## Firebase setup

1. In Firebase Authentication, enable the **Email/Password** provider.
2. Create the Firestore database for the configured Firebase project.
3. Deploy `firestore.rules` and `firestore.indexes.json` before using the app:

   ```sh
   firebase deploy --only firestore:rules,firestore:indexes
   ```

4. Run the web app with `npm run dev`.

New accounts create a `users/{uid}` profile. Groups and events follow the collection paths and field names in `doc/AgreeGo_Firestore_Schema.md`. Group invitations, event plan generation, plan locking, payment setup, chat import, and the decision engine require the Cloud Functions described in that schema; the client does not write their server-owned data.

## Development

Install the dependencies with `npm ci`, then start the local server with `npm run dev`.
