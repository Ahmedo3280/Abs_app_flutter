# Smart Attendance System - Backend Setup Guide

## Prerequisites

### Required Software
1. **PHP 8.2 or higher** - [Download PHP](https://www.php.net/downloads)
2. **Composer** - [Download Composer](https://getcomposer.org/download/)
3. **MySQL Database** (via XAMPP or Laragon)
   - **XAMPP**: [Download XAMPP](https://www.apachefriends.org/)
   - **Laragon**: [Download Laragon](https://laragon.org/download/)
4. **Postman** (for API testing) - [Download Postman](https://www.postman.com/downloads/)

---

## Setup Instructions

### Step 1: Install Dependencies
```bash
cd c:\project\smart_attendance_backend
composer install
```

### Step 2: Configure Environment
1. Copy the `.env.example` file to `.env`:
```bash
copy .env.example .env
```

2. Open `.env` and configure your database connection:
```env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=smart_attendance
DB_USERNAME=root
DB_PASSWORD=
```

3. Generate application key:
```bash
php artisan key:generate
```

### Step 3: Create Database
1. Start XAMPP or Laragon
2. Open phpMyAdmin (http://localhost/phpmyadmin)
3. Create a new database named `smart_attendance`

### Step 4: Run Migrations and Seeders
```bash
php artisan migrate:fresh --seed
```

This will create all tables and populate them with sample data:
- **Admin User**: admin@example.com / password123
- **Teacher 1**: ahmed@example.com / password123
- **Teacher 2**: fatima@example.com / password123
- 3 Classes with students

### Step 5: Start Development Server
```bash
php artisan serve
```

The API will be available at: `http://127.0.0.1:8000`

---

## API Endpoints

### Authentication
- `POST /api/register` - Register a new user (restricted to teacher role only)
- `POST /api/login` - Login
- `POST /api/logout` - Logout (requires auth)
- `GET /api/user` - Get current user (requires auth)

**Note**: Registration is limited to teacher role. Admin accounts must be created by existing admin users through the admin panel.

### Admin Endpoints (requires admin role)
- `POST /api/admin/teachers` - Create a teacher
- `GET /api/admin/teachers` - Get all teachers
- `POST /api/admin/classes` - Create a class
- `GET /api/admin/classes` - Get all classes
- `POST /api/admin/assign-teacher` - Assign teacher to class
- `POST /api/admin/students` - Create a student
- `GET /api/admin/students` - Get all students
- `GET /api/admin/statistics` - Get overall statistics
- `GET /api/admin/attendance-report` - Get attendance report

### Teacher Endpoints (requires authentication)
- `GET /api/teacher/my-classes` - Get teacher's assigned classes
- `GET /api/teacher/classes/{classId}/students` - Get students in a class
- `POST /api/teacher/attendance` - Submit attendance
- `GET /api/teacher/classes/{classId}/attendance` - Get attendance for a date
- `GET /api/teacher/classes/{classId}/stats` - Get class statistics

---

## Testing the API with Postman

### 1. Login as Admin
```
POST http://127.0.0.1:8000/api/login
Content-Type: application/json

{
  "email": "admin@example.com",
  "password": "password123"
}
```

Copy the `token` from the response.

### 2. Add Authorization Header
For all protected routes, add:
```
Authorization: Bearer YOUR_TOKEN_HERE
```

### 3. Create a New Teacher (Admin Only)
```
POST http://127.0.0.1:8000/api/admin/teachers
Authorization: Bearer YOUR_TOKEN_HERE
Content-Type: application/json

{
  "name": "New Teacher",
  "email": "newteacher@example.com",
  "password": "password123"
}
```

### 4. Submit Attendance (Teacher)
Login as teacher first, then:
```
POST http://127.0.0.1:8000/api/teacher/attendance
Authorization: Bearer YOUR_TOKEN_HERE
Content-Type: application/json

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
    }
  ]
}
```

---

## Database Structure

### Tables
1. **users** - Admin and Teacher accounts
   - id, name, email, password, role (admin/teacher)

2. **classes** - Class/Section information
   - id, name, department, level

3. **teacher_class** - Links teachers to classes (pivot table)
   - id, user_id, class_id

4. **students** - Student records
   - id, name, email, class_id

5. **attendances** - Daily attendance records
   - id, student_id, class_id, date, status (present/absent)

---

## Troubleshooting

### Issue: Migration Error
**Solution**: Make sure MySQL is running and database credentials in `.env` are correct.

### Issue: Token Mismatch
**Solution**: Run `php artisan config:clear` and restart the server.

### Issue: CORS Error (when testing with Flutter)
**Solution**: Install Laravel CORS package:
```bash
composer require fruitcake/laravel-cors
```

---

## Next Steps: Flutter Frontend

Once the backend is running successfully:
1. Install Flutter SDK
2. Create a new Flutter project
3. Use the `http` or `dio` package to connect to the API
4. Implement login screen and role-based navigation
5. Build Admin and Teacher interfaces

---

## Sample Credentials

### Admin
- Email: admin@example.com
- Password: password123

### Teachers
- Ahmed Hassan: ahmed@example.com / password123
- Fatima Ali: fatima@example.com / password123

---

## Support

For issues or questions, check:
- Laravel Documentation: https://laravel.com/docs
- Laravel Sanctum: https://laravel.com/docs/sanctum
- Flutter HTTP Package: https://pub.dev/packages/http
