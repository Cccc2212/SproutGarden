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
