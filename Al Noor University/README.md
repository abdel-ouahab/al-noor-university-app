# 🎓 University App — Flutter Frontend

Mobile app for University Course Registration System.

---

## 📱 Screens

### Auth
- **Splash** — auto-login check
- **Login** — email + password

### Admin
- **Dashboard** — stats + quick actions
- **Courses** — full CRUD (add/edit/delete)
- **Students** — list with search + student detail
- **Student Detail** — courses, payments history, record payment
- **Payments** — all payments overview
- **Add Student** — create new student account

### Student
- **Dashboard** — personal stats + fee summary
- **Browse Courses** — enroll / cancel enrollment
- **My Courses** — enrolled courses + payment summary

---

## 🚀 Setup

### 1. Install dependencies
```bash
flutter pub get
```

### 2. Add Cairo font files
Download Cairo font from Google Fonts:
https://fonts.google.com/specimen/Cairo

Place files in `assets/fonts/`:
```
assets/fonts/Cairo-Regular.ttf
assets/fonts/Cairo-Bold.ttf
assets/fonts/Cairo-ExtraBold.ttf
```

Create the `assets/fonts/` folder if it doesn't exist.

### 3. Configure API URL

Edit `lib/utils/constants.dart`:

```dart
class AppConfig {
  // Android emulator
  static const baseUrl = 'http://10.0.2.2:3000/api';

  // iOS simulator
  // static const baseUrl = 'http://localhost:3000/api';

  // Real device (use your machine's local IP)
  // static const baseUrl = 'http://192.168.1.x:3000/api';
}
```

### 4. Android — allow HTTP (for development)

In `android/app/src/main/AndroidManifest.xml`, inside `<application>`:
```xml
android:usesCleartextTraffic="true"
```

### 5. Run
```bash
# Start backend first
cd university-backend && npm run dev

# Then run Flutter
flutter run
```

---

## 📁 Project Structure

```
lib/
├── main.dart
├── utils/
│   └── constants.dart        ← Colors, theme, API URL
├── models/
│   └── models.dart           ← All data models
├── services/
│   ├── auth_service.dart     ← Login, logout, token storage
│   ├── api_service.dart      ← Base HTTP helper
│   └── data_services.dart    ← Courses, enrollments, students, payments
├── widgets/
│   └── widgets.dart          ← Reusable UI components
└── screens/
    ├── auth/
    │   ├── splash_screen.dart
    │   └── login_screen.dart
    ├── admin/
    │   ├── admin_dashboard.dart
    │   ├── admin_courses.dart
    │   ├── admin_students.dart
    │   ├── admin_student_detail.dart
    │   ├── admin_payments.dart
    │   └── admin_add_student.dart
    └── student/
        ├── student_dashboard.dart
        ├── student_browse.dart
        └── student_my_courses.dart
```

---

## 🔑 Default Accounts (password: `password`)
| Role | Email |
|------|-------|
| Admin | admin@univ.dz |
| Student | ahmed@univ.dz |
| Student | fatima@univ.dz |
