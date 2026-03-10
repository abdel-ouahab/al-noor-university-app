# 🎓 Al Noor University — Course Registration System

A full-stack **university course registration platform** built with a **Flutter** mobile app and a **Node.js / Express** REST API backend.

---

## 🗂️ Project Structure

```
univ-app/
├── Al Noor University/        # 📱 Flutter mobile application
└── university-backend/        # 🖥️  Node.js REST API
```

---

## ✨ Features

### 👔 Admin
- Live dashboard: student count, revenue, pending payments
- Full **CRUD** for courses
- View enrolled students with financial breakdowns
- Record & delete student payments
- Register new student accounts
- Edit own profile (name & password)

### 👨‍🎓 Student
- Personal dashboard: fees total / paid / remaining
- Browse and enroll in available courses
- View enrolled courses and payment history
- Edit own profile (name & password)

---

## ⚙️ Backend Setup

> See [`university-backend/README.md`](./university-backend/README.md) for the full API reference.

```bash
cd university-backend
npm install
npm run dev      # development — hot reload on :3000
npm start        # production
```

### 🔑 Default Accounts (password: `password`)

| Role    | Email            |
|---------|------------------|
| Admin   | admin@univ.dz    |
| Student | ahmed@univ.dz    |
| Student | fatima@univ.dz   |
| Student | youssef@univ.dz  |

---

## 📱 Flutter App Setup

```bash
cd "Al Noor University"
flutter pub get
flutter run
```

### 🔧 Configure the Backend URL

Open `lib/utils/constants.dart` and set the right address for your device:

```dart
class AppConfig {
  static const baseUrl = 'http://10.0.2.2:3000/api';   // Android emulator
  static const baseUrl = 'http://localhost:3000/api';   // iOS simulator
  static const baseUrl = 'http://192.168.x.x:3000/api'; // Real device (your local IP)
}
```

---

## 🏛️ Architecture

```
Flutter App  ──── HTTP/JSON ────▶  Express API  ──── Read/Write ────▶  JSON Files
  (Dart)                           (Node.js)                          data/*.json
```

| Layer         | Technology                            |
|---------------|---------------------------------------|
| Mobile App    | Flutter 3 · Dart · Cairo font         |
| HTTP Client   | `http` package · `shared_preferences` |
| Backend       | Node.js · Express.js                  |
| Auth          | JWT (7-day expiry) · bcryptjs         |
| Database      | Flat JSON files (no external DB)      |

---

## 📡 API Overview

| Group           | Base Path           | Description                     |
|-----------------|---------------------|---------------------------------|
| Authentication  | `/api/auth`         | Login, register, profile update |
| Courses         | `/api/courses`      | Course CRUD (admin)             |
| Enrollments     | `/api/enrollments`  | Enroll / view / cancel          |
| Students        | `/api/students`     | Student management (admin)      |
| Payments        | `/api/payments`     | Payment records (admin)         |

All protected routes require:
```
Authorization: Bearer <JWT token>
```

---

## 🧰 Tech Stack

### Backend
| Package        | Purpose                    |
|----------------|----------------------------|
| express        | HTTP framework             |
| bcryptjs       | Password hashing           |
| jsonwebtoken   | JWT auth                   |
| uuid           | Unique ID generation       |
| cors           | Cross-origin support       |
| nodemon        | Dev hot-reload             |

### Flutter
| Package               | Purpose                       |
|-----------------------|-------------------------------|
| http                  | API calls                     |
| shared_preferences    | Local JWT storage             |
| provider              | State management              |
| flutter_localizations | Multi-language support        |
| intl                  | Date/number formatting        |
| flutter_spinkit       | Loading animations            |

---

## 🗄️ Data Storage

| File                     | Contents                          |
|--------------------------|-----------------------------------|
| `data/users.json`        | Accounts with hashed passwords    |
| `data/courses.json`      | Course catalog                    |
| `data/enrollments.json`  | Student–course enrollment records |
| `data/payments.json`     | Payment transaction history       |
