<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\AdminController;
use App\Http\Controllers\TeacherController;

// Authentication
Route::post('/login', [AuthController::class, 'login']);
Route::post('/register', [AuthController::class, 'register']);

// Protected routes
Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/user', [AuthController::class, 'user']);

    // Admin routes (only accessible by admin)
    Route::middleware('admin')->group(function () {
        Route::post('/admin/teachers', [AdminController::class, 'createTeacher']);
        Route::get('/admin/teachers', [AdminController::class, 'getTeachers']);
        Route::post('/admin/classes', [AdminController::class, 'createClass']);
        Route::post('/admin/classes-with-teacher', [AdminController::class, 'createClassWithTeacher']);
        Route::get('/admin/classes', [AdminController::class, 'getClasses']);
        Route::post('/admin/assign-teacher', [AdminController::class, 'assignTeacher']);
        Route::post('/admin/students', [AdminController::class, 'createStudent']);
        Route::get('/admin/students', [AdminController::class, 'getStudents']);
        Route::get('/admin/statistics', [AdminController::class, 'getStatistics']);
        Route::get('/admin/attendance-report', [AdminController::class, 'getAttendanceReport']);
    });

    // Teacher routes (accessible by teachers)
    Route::get('/teacher/my-classes', [TeacherController::class, 'getMyClasses']);
    Route::get('/teacher/classes/{classId}/students', [TeacherController::class, 'getClassStudents']);
    Route::post('/teacher/attendance', [TeacherController::class, 'submitAttendance']);
    Route::get('/teacher/classes/{classId}/attendance', [TeacherController::class, 'getAttendance']);
    Route::get('/teacher/classes/{classId}/stats', [TeacherController::class, 'getClassStats']);
    Route::get('/teacher/dashboard-stats', [TeacherController::class, 'getTeacherDashboardStats']);
});