<img width="284" height="561" alt="image" src="https://github.com/user-attachments/assets/b7ae8d04-346d-447b-9a1b-b8abc962af21" /># LetsPlay
<p align="center"><img width="180" height="180" alt="app_icon1" src="https://github.com/user-attachments/assets/1caef651-efad-4289-9167-88b24bc73e71" />

LetsPlay is a Flutter-based mobile application that connects gamers with gaming companions (Playmates). Users can discover gaming services, explore Playmate profiles, book gaming sessions, and communicate with service providers.

The platform provides three dedicated roles: Customer, Playmate (Service Provider), and Admin, each with different features and responsibilities.

## ✨ Features
<img width="264" height="583" alt="image" src="https://github.com/user-attachments/assets/e2471085-be15-4835-8785-f98adf9a3238" />
<img width="269" height="562" alt="image" src="https://github.com/user-attachments/assets/6ad4c0b8-71b0-48ad-911d-9dedc91e6d64" />
<img width="269" height="565" alt="image" src="https://github.com/user-attachments/assets/05e54465-0029-4797-a9d8-4ad1f90c19ae" />
<img width="284" height="561" alt="image" src="https://github.com/user-attachments/assets/b22924ef-11ff-4a1c-b35f-fd412a6a01e0" />

### 👤 Customer
- Register and log in.
- Browse popular games and gaming services.
- Search and filter Playmates.
- View Playmate profiles, ratings, and services.
- Book gaming sessions.
- Manage bookings and booking history.
- Communicate with Playmates.
- Receive notifications.
- Manage personal profiles.

### 🎮 Playmate (Service Provider)
- Manage personal profiles.
- Create and manage gaming service listings.
- Set service prices and availability.
- Receive and manage booking requests.
- Accept or reject bookings.
- Communicate with customers.
- View ratings, reviews, and earnings.

### 🛡️ Admin
- Manage customer and Playmate accounts.
- Review Playmate verification requests.
- Manage gaming service listings.
- Monitor bookings.
- Handle complaints and disputes.
- View platform statistics and reports.

### 🌙 Additional Features
- Light and Dark Mode.
- Firebase authentication.
- Real-time database integration.
- Push notifications.
- Responsive Flutter UI.

## 🛠️ Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform mobile development |
| Dart | Application programming language |
| Firebase Authentication | User authentication |
| Cloud Firestore | Application database |
| Firebase Storage | Image and file storage |
| Firebase Cloud Messaging | Push notifications |
| Cloud Functions | Backend operations |
| Provider | State management |

## 📋 Requirements

Before running the project, install:

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- Android Emulator or a physical Android device
- Git

## 🚀 Getting Started

### 1. Clone the Repository

```bash
git clone https://github.com/YOUR-USERNAME/LetsPlay.git
```

### 2. Open the Project

```bash
cd LetsPlay
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Firebase Configuration

The project uses Firebase for authentication, database operations, file storage, notifications, and backend functionality.

The existing Firebase configuration is provided through:

```text
lib/firebase_options.dart
```

Ensure the Firebase project configuration and required Android Google Services configuration are available.

Do not replace the existing Firebase project configuration with your own unless you intend to connect a different Firebase project.

### 5. Run the Application

```bash
flutter run
```

To check connected devices:

```bash
flutter devices
```

## 📁 Project Structure

```text
LetsPlay/
├── android/
├── assets/
├── lib/
│   ├── main.dart
│   ├── firebase_options.dart
│   ├── services/
│   ├── screens/
│   ├── widgets/
│   ├── models/
│   └── theme/
├── test/
├── web/
├── windows/
├── README.md
├── analysis_options.yaml
├── devtools_options.yaml
├── firebase.json
├── firestore.indexes.json
├── letsplay.iml
├── package-lock.json
├── pubspec.yaml
└── storage.rules
```

*The folder structure above is a general overview. Actual directories may differ depending on the current project.*

## 🧪 Run Tests

Check the project for potential issues:

```bash
flutter analyze
```

Run automated tests:

```bash
flutter test
```

## 📌 Project Information

- Project Name: LetsPlay
- Platform: Mobile Application
- Framework: Flutter
- Backend: Firebase
- Project Type: Gaming Service Marketplace

