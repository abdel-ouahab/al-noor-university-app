# 🎓 University Course Registration — Node.js Backend

REST API built with **Express.js** + **JSON file storage**.

---

## 🚀 Installation & Run

```bash
npm install
npm run dev      # development (nodemon)
npm start        # production
```

Server runs at: `http://localhost:3000`

---

## 🔑 Default Accounts (password: `password`)

| Role    | Email               |
|---------|---------------------|
| Admin   | admin@univ.dz       |
| Student | ahmed@univ.dz       |
| Student | fatima@univ.dz      |
| Student | youssef@univ.dz     |

---

## 📁 Project Structure

```
university-backend/
├── server.js              # Entry point
├── package.json
├── data/                  # JSON file database
│   ├── users.json
│   ├── courses.json
│   ├── enrollments.json
│   └── payments.json
├── middleware/
│   ├── auth.js            # JWT middleware
│   └── db.js              # JSON read/write helper
└── routes/
    ├── auth.js            # Login / Register / Me
    ├── courses.js         # CRUD courses
    ├── enrollments.js     # Student enrollments
    ├── students.js        # Student management
    └── payments.js        # Payment management
```

---

## 🔐 Authentication

All routes (except login) require a JWT token in the header:

```
Authorization: Bearer <token>
```

---

## 📡 API Endpoints

### AUTH — `/api/auth`

| Method | Endpoint           | Access | Description          |
|--------|--------------------|--------|----------------------|
| POST   | `/login`           | Public | Login (get token)    |
| POST   | `/register`        | Admin  | Create user account  |
| GET    | `/me`              | Auth   | Get my profile       |

**Login example:**
```json
POST /api/auth/login
{
  "email": "admin@univ.dz",
  "password": "password"
}
```
**Response:**
```json
{
  "success": true,
  "token": "eyJ...",
  "user": { "id": "admin-001", "name": "مدير النظام", "role": "admin" }
}
```

---

### COURSES — `/api/courses`

| Method | Endpoint        | Access  | Description             |
|--------|-----------------|---------|-------------------------|
| GET    | `/`             | Auth    | List all courses        |
| GET    | `/:id`          | Auth    | Get one course          |
| POST   | `/`             | Admin   | Create new course       |
| PUT    | `/:id`          | Admin   | Update course           |
| DELETE | `/:id`          | Admin   | Delete course           |

**Create course body:**
```json
{
  "id": "CS101",
  "name": "مدخل إلى البرمجة",
  "startDate": "2025-09-01",
  "endDate": "2025-12-31",
  "price": 15000
}
```

---

### ENROLLMENTS — `/api/enrollments`

| Method | Endpoint                    | Access  | Description                    |
|--------|-----------------------------|---------|--------------------------------|
| GET    | `/`                         | Admin   | All enrollments                |
| GET    | `/my`                       | Student | My enrolled courses + fees     |
| GET    | `/student/:studentId`       | Admin   | One student's enrollments      |
| POST   | `/`                         | Student | Enroll in a course             |
| DELETE | `/:enrollmentId`            | Auth    | Cancel enrollment              |

**Enroll body:**
```json
{ "courseId": "CS101" }
```

**GET /my response:**
```json
{
  "enrollments": [...],
  "summary": {
    "totalCourses": 2,
    "totalFees": 27000,
    "totalPaid": 20000,
    "remaining": 7000
  }
}
```

---

### STUDENTS — `/api/students`

| Method | Endpoint   | Access  | Description                          |
|--------|------------|---------|--------------------------------------|
| GET    | `/`        | Admin   | All students with fees summary       |
| GET    | `/:id`     | Auth    | Student detail + courses + payments  |
| DELETE | `/:id`     | Admin   | Delete student + their data          |

---

### PAYMENTS — `/api/payments`

| Method | Endpoint               | Access  | Description                    |
|--------|------------------------|---------|--------------------------------|
| GET    | `/`                    | Admin   | All payments                   |
| GET    | `/student/:studentId`  | Auth    | Payments for a student         |
| POST   | `/`                    | Admin   | Record a payment               |
| DELETE | `/:id`                 | Admin   | Delete payment record          |

**Record payment body:**
```json
{
  "studentId": "student-001",
  "amount": 15000,
  "note": "دفع جزئي"
}
```

---

## ✅ Response Format

All responses follow this structure:
```json
{
  "success": true | false,
  "message": "...",
  "data": { ... }
}
```

---

## 🔄 Flutter Integration Tips

```dart
// Base URL
const baseUrl = 'http://10.0.2.2:3000/api'; // Android emulator
const baseUrl = 'http://localhost:3000/api';  // iOS simulator

// Add token to every request
headers: {
  'Content-Type': 'application/json',
  'Authorization': 'Bearer $token',
}
```
