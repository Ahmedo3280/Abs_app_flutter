<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Classes;
use App\Models\Student;
use App\Models\Attendance;
use Carbon\Carbon;
use Illuminate\Support\Facades\DB;

class TeacherController extends Controller
{
    // Get classes assigned to the logged-in teacher
    public function getMyClasses(Request $request)
    {
        $teacher = $request->user();
        
        $classes = $teacher->classes()->withCount('students')->get();
        
        return response()->json(['classes' => $classes]);
    }

    // Get students in a specific class
    public function getClassStudents($classId, Request $request)
    {
        $teacher = $request->user();
        
        // Verify that the teacher is assigned to this class
        if (!$teacher->classes()->where('classes.id', $classId)->exists()) {
            return response()->json([
                'message' => 'Unauthorized. You are not assigned to this class.',
            ], 403);
        }

        $students = Student::where('class_id', $classId)->get();
        
        return response()->json(['students' => $students]);
    }

    // Submit attendance for multiple students
    public function submitAttendance(Request $request)
    {
        $request->validate([
            'class_id' => 'required|exists:classes,id',
            'date' => 'required|date',
            'attendances' => 'required|array',
            'attendances.*.student_id' => 'required|exists:students,id',
            'attendances.*.status' => 'required|in:present,absent',
        ]);

        $teacher = $request->user();
        
        // Verify that the teacher is assigned to this class
        if (!$teacher->classes()->where('classes.id', $request->class_id)->exists()) {
            return response()->json([
                'message' => 'Unauthorized. You are not assigned to this class.',
            ], 403);
        }

        $date = Carbon::parse($request->date);
        
        foreach ($request->attendances as $attendance) {
            Attendance::updateOrCreate(
                [
                    'student_id' => $attendance['student_id'],
                    'class_id' => $request->class_id,
                    'date' => $date,
                ],
                [
                    'status' => $attendance['status'],
                ]
            );
        }

        return response()->json([
            'message' => 'Attendance submitted successfully',
        ]);
    }

    // Get attendance records for a class on a specific date
    public function getAttendance($classId, Request $request)
    {
        $request->validate([
            'date' => 'required|date',
        ]);

        $teacher = $request->user();
        
        // Verify that the teacher is assigned to this class
        if (!$teacher->classes()->where('classes.id', $classId)->exists()) {
            return response()->json([
                'message' => 'Unauthorized. You are not assigned to this class.',
            ], 403);
        }

        $date = Carbon::parse($request->date);
        
        $attendances = Attendance::where('class_id', $classId)
            ->where('date', $date)
            ->with('student')
            ->get();
        
        return response()->json(['attendances' => $attendances]);
    }

    // Get attendance statistics for a specific class
    public function getClassStats($classId, Request $request)
    {
        $teacher = $request->user();
        
        // Verify that the teacher is assigned to this class
        if (!$teacher->classes()->where('classes.id', $classId)->exists()) {
            return response()->json([
                'message' => 'Unauthorized. You are not assigned to this class.',
            ], 403);
        }

        $totalStudents = Student::where('class_id', $classId)->count();
        
        $attendanceStats = Attendance::where('class_id', $classId)
            ->select('date', 
                DB::raw('SUM(CASE WHEN status = "present" THEN 1 ELSE 0 END) as present_count'),
                DB::raw('SUM(CASE WHEN status = "absent" THEN 1 ELSE 0 END) as absent_count')
            )
            ->groupBy('date')
            ->orderBy('date', 'desc')
            ->get();
        
        return response()->json([
            'total_students' => $totalStudents,
            'attendance_stats' => $attendanceStats,
        ]);
    }

    // Get comprehensive class statistics for teacher dashboard
    public function getTeacherDashboardStats(Request $request)
    {
        $teacher = $request->user();
        
        // Get all classes assigned to this teacher
        $classes = $teacher->classes()->withCount('students')->get();
        
        $classStats = [];
        
        foreach ($classes as $class) {
            $totalStudents = $class->students_count;
            
            // Get recent attendance data (last 30 days)
            $recentAttendance = Attendance::where('class_id', $class->id)
                ->where('date', '>=', Carbon::now()->subDays(30))
                ->select(
                    DB::raw('COUNT(DISTINCT date) as total_days'),
                    DB::raw('SUM(CASE WHEN status = "present" THEN 1 ELSE 0 END) as total_present'),
                    DB::raw('COUNT(*) as total_records')
                )
                ->first();
            
            $attendancePercentage = 0;
            if ($recentAttendance && $recentAttendance->total_days > 0 && $totalStudents > 0) {
                $expectedTotal = $totalStudents * $recentAttendance->total_days;
                $attendancePercentage = round(($recentAttendance->total_present / $expectedTotal) * 100, 1);
            }
            
            $classStats[] = [
                'id' => $class->id,
                'name' => $class->name,
                'department' => $class->department,
                'level' => $class->level,
                'student_count' => $totalStudents,
                'attendance_percentage' => $attendancePercentage,
                'total_days' => $recentAttendance ? $recentAttendance->total_days : 0
            ];
        }
        
        return response()->json([
            'class_stats' => $classStats
        ]);
    }
}
