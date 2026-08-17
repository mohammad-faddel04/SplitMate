# SplitMate 💸

A modern **expense splitting app** built with Flutter & Firebase. Split bills with friends, track group expenses, settle debts, and export PDF reports — all in real time.

---

## ✨ Features

- 🔐 **Authentication** — Email/password sign-up, login, password reset, and account deletion
- 👥 **Groups** — Create groups, invite members by email, join via invite code
- 💰 **Expenses** — Add expenses with Equal, Percentage, or Exact split methods
- ⚖️ **Balance Simplification** — Automatically minimizes the number of payments needed
- 💳 **Payment Methods** — Save credit/debit cards and use them for settlements
- 🔔 **Push Notifications** — Real-time notifications when expenses are added or updated
- 📄 **PDF Export** — Generate and share full group expense reports
- 💬 **Group Chat** — In-group messaging with reactions and replies
- 🖼️ **Profile Management** — Change name, email, password, profile picture

---

## 🏗️ Architecture

This project follows **Clean Architecture** principles:

```
lib/
├── data/
│   ├── models/          # Firestore data models (fromJson/toJson)
│   └── repositories/    # Firebase repository implementations
├── domain/
│   ├── entities/        # Pure business objects
│   ├── interfaces/      # Abstract repository contracts
│   ├── providers/       # ChangeNotifier state management
│   ├── services/        # Business logic services
│   └── strategies/      # Payment strategy pattern
├── screens/             # UI screens
├── widgets/             # Reusable UI components
├── utils/               # Helpers & utilities
└── main.dart
```

**Key patterns used:**
- Repository Pattern (data abstraction)
- Strategy Pattern (payment methods)
- Dependency Injection (GetIt)
- Functional Error Handling (fpdart `Either`)

---

## 🛠️ Tech Stack

| Layer | Technology |
|-------|-----------|
| Framework | Flutter |
| Backend | Firebase (Auth, Firestore, Storage, Messaging) |
| State Management | Provider |
| Dependency Injection | GetIt |
| Error Handling | fpdart |
| PDF Generation | pdf + share_plus |
| Notifications | flutter_local_notifications |
| Contacts | flutter_contacts |

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK `^3.10.1`
- A Firebase project with Android & Web apps configured

### Setup

1. **Clone the repo**
   ```bash
   git clone https://github.com/YOUR_USERNAME/sliptmate.git
   cd sliptmate
   ```

2. **Configure Firebase**

   This project requires Firebase. You must provide your own config files:

   - Download `google-services.json` from your Firebase Console and place it at:
     ```
     android/app/google-services.json
     ```
   - Create `lib/firebase_options.dart` using the [FlutterFire CLI](https://firebase.flutter.dev/docs/cli/):
     ```bash
     dart pub global activate flutterfire_cli
     flutterfire configure
     ```

   > ⚠️ These files are in `.gitignore` and will never be committed. Keep them private.

3. **Install dependencies**
   ```bash
   flutter pub get
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

---

## 📁 Firebase Collections

The app uses the following Firestore structure:

```
users/{uid}
groups/{groupId}
  └── expenses/{expenseId}
  └── messages/{messageId}
notifications/{uid}/items/{notifId}
```

---

## 🔒 Security Notes

- `firebase_options.dart` is **gitignored** — never commit your API keys
- `google-services.json` is **gitignored**
- Firebase App Check is enabled to prevent API abuse

---

## 📸 Screenshots

> Coming soon

---

## 🤝 Contributing

Pull requests are welcome. For major changes, please open an issue first to discuss what you would like to change.

---

## 📄 License

This project is for educational purposes.
