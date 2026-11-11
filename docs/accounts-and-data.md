# Accounts and where data is saved

## Right now (no setup needed)
- Accounts and each person's garden are saved **on the iPhone only**, in UserDefaults.
- Passwords are stored as a SHA-256 hash, never as plain text.
- Sign up and log in work, but only on the same phone.
- Keys: `sprout.appData.v1` (current garden), `sprout.account` (who is logged in),
  `sprout.localAccounts` (accounts on this phone), `sprout.garden.<id>` (each account's garden).

## To log in on other devices: Firebase
Once the Firebase packages are added, `Logic/AccountService.swift` switches over by itself (`#if canImport`).

- **Firebase Authentication** stores accounts (email + password).
- **Cloud Firestore** stores each garden: `users/{uid}` → `name`, `garden` (JSON text), `updatedAt`.
- Changes upload about 2 seconds after each save. Logging in on a new phone downloads the garden.

### Setup
1. console.firebase.google.com → Add project → add an iOS app with the app's Bundle ID.
2. Download `GoogleService-Info.plist` and drag it into the `SproutGarden` folder in Xcode (tick the app target).
3. Xcode → File → Add Package Dependencies → `https://github.com/firebase/firebase-ios-sdk` → add **FirebaseAuth** and **FirebaseFirestore**.
4. Firebase console → Authentication → Sign-in method → turn on **Email/Password**.
5. Firebase console → Firestore Database → Create database, then paste these rules:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{uid} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
    }
  }
}
```

Don't add the packages without the plist: the app will crash on launch.

# Reminders (notifications)
- Real iPhone notifications, scheduled on the phone (no server). File: `Logic/Reminders.swift`.
- Off until the user turns on **Daily reminders** in Profile (iOS then asks for permission).
- Planned 7 days ahead each time the app closes. Today's check-in and reflect reminders are skipped if already done.
- The bell screen shows today's reminders that have already gone off.
- To add one, add a line to `Reminders.all`, e.g.
  `Reminder(id: "walk", hour: 17, minute: 0, title: "Quick walk{name}?", body: "Ten minutes outside.", icon: "figure.walk", tree: .physical)`

# Passwords
- Sign up asks for the password twice and checks they match before creating the account.
- **Forgot password?** (log-in screen) and **Change password** (Profile) send a reset email
  with `Auth.auth().sendPasswordReset(withEmail:)`.
- The email link opens `web/reset-password.html`: the user types the new password twice,
  it checks they match (6+ characters), then saves it with Firebase.
- Until that page is published, Firebase's own simple reset page is used (one password box).

## Publish the reset page (Firebase Hosting, free)
1. Install Node from nodejs.org (LTS), then in Terminal: `cd` into the repo folder.
2. `npx firebase-tools login`
3. `npx firebase-tools deploy --only hosting`  → it prints `https://sprout-39c99.web.app`
4. Firebase console → Authentication → Templates → Password reset → ✏️ edit →
   **Customize action URL** → `https://sprout-39c99.web.app/reset-password.html` → Save.
