# Leaderboard setup (Firebase, free tier)

1. https://console.firebase.google.com -> Add project.
2. Build -> Authentication -> Get started -> enable **Email/Password**.
3. Build -> Firestore Database -> Create database (production mode, any region).
4. Firestore -> Rules, paste and Publish:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{db}/documents {
    match /scores/{uid} {
      allow read: if true;
      allow create, update: if request.auth != null && request.auth.uid == uid
        && request.resource.data.keys().hasOnly(['nickname','score','day','won','games','wins','fastestWin','maxDay'])
        && request.resource.data.score is int;
    }
  }
}
```
5. Project settings -> General: copy **Project ID** and **Web API Key** into
   `lib/online/firebase_config.dart`.
6. `flutter pub get`, then a full restart (`flutter run`).

Note: the Web API key is meant to be public; the rules above protect the data.
Scores come from the client, so a determined cheater could fake one.
