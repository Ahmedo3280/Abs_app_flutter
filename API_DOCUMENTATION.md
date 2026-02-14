# Smart Attendance System - API Documentation

Base URL: `http://127.0.0.1:8000/api`

## Authentication

All protected endpoints require a Bearer token in the Authorization header:
```
Authorization: Bearer YOUR_TOKEN_HERE
```

---

## 1. Authentication Endpoints

### 1.1 Register
Create a new user account. Only teacher role is allowed during registration. Admin accounts must be created by other admins.

**Endpoint:** `POST /register`

**Request Body:**
```json
{
  "name": "John Doe",
  "email": "john@example.com",
  "password": "password123",
  "role": "teacher"
}
```

**Response (201):**
```json
{
  "message": "User created successfully",
  "token": "1|abc123...",
  "user": {
    "id": 1,
    "name": "John Doe",
    "email": "john@example.com",
    "role": "teacher"
  }
}
```

---

### 1.2 Login
Authenticate a user and get access token.

**Endpoint:** `POST /login`

**Request Body:**
```json
{
  "email": "admin@example.com",
  "password": "password123"
}
```

**Response (200):**
```json
{
  "message": "Login successful",
  "token": "2|xyz789...",
  "user": {
    "id": 1,
    "name": "Admin User",
    "email": "admin@example.com",
    "role": "admin"
  }
}
```

---

### 1.3 Get Current User
Get authenticated user information.

**Endpoint:** `GET /user`

**Headers:** `Authorization: Bearer {token}`

**Response (200):**
```json
{
  "user": {
    "id": 1,
    "name": "Admin User",
    "email": "admin@example.com",
    "role": "admin"
  }
}
```

---

### 1.4 Logout
Revoke current access token.

**Endpoint:** `POST /logout`

**Headers:** `Authorization: Bearer {token}`

**Response (200):**
```json
{
  "message": "Logged out successfully"
}
```

---

## 2. Admin Endpoints

**Note:** All admin endpoints require `role: admin`

### 2.1 Create Teacher
Create a new teacher account.

**Endpoint:** `POST /admin/teachers`

**Headers:** `Authorization: Bearer {token}`

**Request Body:**
```json
{
  "name": "Ahmed Hassan",
  "email": "ahmed@example.com",
  "password": "password123"
}
```

**Response (201):**
```json
{
  "message": "Teacher created successfully",
  "teacher": {
    "id": 2,
    "name": "Ahmed Hassan",
    "email": "ahmed@example.com",
    "role": "teacher"
  }
}
```

---

### 2.2 Get All Teachers
Retrieve list of all teachers.

**Endpoint:** `GET /admin/teachers`

**Headers:** `Authorization: Bearer {token}`

**Response (200):**
```json
{
  "teachers": [
    {
      "id": 2,
      "name": "Ahmed Hassan",
      "email": "ahmed@example.com",
      "role": "teacher"
    }
  ]
}
```

---

### 2.3 Create Class
Create a new class/section.

**Endpoint:** `POST /admin/classes`

**Headers:** `Authorization: Bearer {token}`

**Request Body:**
```json
{
  "name": "Class 1A",
  "department": "Science",
  "level": "Grade 1"
}
```

**Response (201):**
```json
{
  "message": "Class created successfully",
  "class": {
    "id": 1,
    "name": "Class 1A",
    "department": "Science",
    "level": "Grade 1"
  }
}
```

---

### 2.4 Get All Classes
Retrieve list of all classes with student count and assigned teachers.

**Endpoint:** `GET /admin/classes`

**Headers:** `Authorization: Bearer {token}`

**Response (200):**
```json
{
  "classes": [
    {
      "id": 1,
      "name": "Class 1A",
      "department": "Science",
      "level": "Grade 1",
      "students_count": 5,
      "teachers": [
        {
          "id": 2,
          "name": "Ahmed Hassan"
        }
      ]
    }
  ]
}
```

---

### 2.5 Assign Teacher to Class
Link a teacher to a class.

**Endpoint:** `POST /admin/assign-teacher`

**Headers:** `Authorization: Bearer {token}`

**Request Body:**
```json
{
  "teacher_id": 2,
  "class_id": 1
}
```

**Response (200):**
```json
{
  "message": "Teacher assigned to class successfully"
}
```

---

### 2.6 Create Student
Add a new student to a class.

**Endpoint:** `POST /admin/students`

**Headers:** `Authorization: Bearer {token}`

**Request Body:**
```json
{
  "name": "Ali Mohammed",
  "email": "ali@student.com",
  "class_id": 1
}
```

**Response (201):**
```json
{
  "message": "Student created successfully",
  "student": {
    "id": 1,
    "name": "Ali Mohammed",
    "email": "ali@student.com",
    "class_id": 1
  }
}
```

---

### 2.7 Get All Students
Retrieve list of all students with their class information.

**Endpoint:** `GET /admin/students`

**Headers:** `Authorization: Bearer {token}`

**Response (200):**
```json
{
  "students": [
    {
      "id": 1,
      "name": "Ali Mohammed",
      "email": "ali@student.com",
      "class_id": 1,
      "class": {
        "id": 1,
        "name": "Class 1A"
      }
    }
  ]
}
```

---

### 2.8 Get Overall Statistics
Get system-wide statistics.

**Endpoint:** `GET /admin/statistics`

**Headers:** `Authorization: Bearer {token}`

**Response (200):**
```json
{
  "total_teachers": 2,
  "total_classes": 3,
  "total_students": 12,
  "today_attendance": {
    "present_count": 8,
    "absent_count": 4
  }
}
```

---

### 2.9 Get Attendance Report
Get attendance records for a date range.

**Endpoint:** `GET /admin/attendance-report`

**Headers:** `Authorization: Bearer {token}`

**Query Parameters:**
- `start_date` (required): Start date (YYYY-MM-DD)
- `end_date` (required): End date (YYYY-MM-DD)
- `class_id` (optional): Filter by class ID

**Example:** `GET /admin/attendance-report?start_date=2026-02-01&end_date=2026-02-28&class_id=1`

**Response (200):**
```json
{
  "attendances": [
    {
      "id": 1,
      "student_id": 1,
      "class_id": 1,
      "date": "2026-02-02",
      "status": "present",
      "student": {
        "id": 1,
        "name": "Ali Mohammed"
      },
      "class": {
        "id": 1,
        "name": "Class 1A"
      }
    }
  ],
  "summary": [
    {
      "date": "2026-02-02",
      "present_count": 3,
      "absent_count": 2
    }
  ]
}
```

---

## 3. Teacher Endpoints

### 3.1 Get My Classes
Get all classes assigned to the logged-in teacher.

**Endpoint:** `GET /teacher/my-classes`

**Headers:** `Authorization: Bearer {token}`

**Response (200):**
```json
{
  "classes": [
    {
      "id": 1,
      "name": "Class 1A",
      "department": "Science",
      "level": "Grade 1",
      "students_count": 5
    }
  ]
}
```

---

### 3.2 Get Class Students
Get all students in a specific class.

**Endpoint:** `GET /teacher/classes/{classId}/students`

**Headers:** `Authorization: Bearer {token}`

**Response (200):**
```json
{
  "students": [
    {
      "id": 1,
      "name": "Ali Mohammed",
      "email": "ali@student.com",
      "class_id": 1
    }
  ]
}
```

**Response (403):** If teacher is not assigned to this class
```json
{
  "message": "Unauthorized. You are not assigned to this class."
}
```

---

### 3.3 Submit Attendance
Submit attendance records for multiple students.

**Endpoint:** `POST /teacher/attendance`

**Headers:** `Authorization: Bearer {token}`

**Request Body:**
```json
{
  "class_id": 1,
  "date": "2026-02-02",
  "attendances": [
    {
      "student_id": 1,
      "status": "present"
    },
    {
      "student_id": 2,
      "status": "absent"
    },
    {
      "student_id": 3,
      "status": "present"
    }
  ]
}
```

**Response (200):**
```json
{
  "message": "Attendance submitted successfully"
}
```

---

### 3.4 Get Attendance by Date
Get attendance records for a specific class and date.

**Endpoint:** `GET /teacher/classes/{classId}/attendance`

**Headers:** `Authorization: Bearer {token}`

**Query Parameters:**
- `date` (required): Date in YYYY-MM-DD format

**Example:** `GET /teacher/classes/1/attendance?date=2026-02-02`

**Response (200):**
```json
{
  "attendances": [
    {
      "id": 1,
      "student_id": 1,
      "class_id": 1,
      "date": "2026-02-02",
      "status": "present",
      "student": {
        "id": 1,
        "name": "Ali Mohammed"
      }
    }
  ]
}
```

---

### 3.5 Get Class Statistics
Get attendance statistics for a specific class.

**Endpoint:** `GET /teacher/classes/{classId}/stats`

**Headers:** `Authorization: Bearer {token}`

**Response (200):**
```json
{
  "total_students": 5,
  "attendance_stats": [
    {
      "date": "2026-02-02",
      "present_count": 3,
      "absent_count": 2
    },
    {
      "date": "2026-02-01",
      "present_count": 4,
      "absent_count": 1
    }
  ]
}
```

---

## Error Responses

### 400 Bad Request
```json
{
  "message": "Validation error",
  "errors": {
    "email": ["The email field is required."]
  }
}
```

### 401 Unauthorized
```json
{
  "message": "Unauthenticated."
}
```

### 403 Forbidden
```json
{
  "message": "Unauthorized. Admin access required."
}
```

### 404 Not Found
```json
{
  "message": "Resource not found."
}
```

### 422 Validation Error
```json
{
  "message": "The given data was invalid.",
  "errors": {
    "email": ["The email has already been taken."]
  }
}
```

---

## Status Codes

- `200` - Success
- `201` - Created
- `400` - Bad Request
- `401` - Unauthorized (not logged in)
- `403` - Forbidden (insufficient permissions)
- `404` - Not Found
- `422` - Validation Error
- `500` - Server Error

---

## Sample Workflow

### Admin Workflow
1. Login as admin
2. Create teachers (`POST /admin/teachers`)
3. Create classes (`POST /admin/classes`)
4. Assign teachers to classes (`POST /admin/assign-teacher`)
5. Create students (`POST /admin/students`)
6. View statistics (`GET /admin/statistics`)

### Teacher Workflow
1. Login as teacher
2. Get assigned classes (`GET /teacher/my-classes`)
3. View students in a class (`GET /teacher/classes/{id}/students`)
4. Submit daily attendance (`POST /teacher/attendance`)
5. View class statistics (`GET /teacher/classes/{id}/stats`)
