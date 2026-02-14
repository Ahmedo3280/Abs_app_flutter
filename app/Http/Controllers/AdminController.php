<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\User;
use App\Models\Classes;
use App\Models\Student;
use App\Models\Attendance;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\DB;
use Carbon\Carbon;

class AdminController extends Controller
{
    // Create a new teacher
    public function createTeacher(Request $request)
    {
        // Verify that the authenticated user is an admin
        $admin = $request->user();
        if (!$admin || $admin->role !== 'admin') {
            return response()->json([
                'message' => 'Unauthorized. Admin access required.',
            ], 403);
        }
        
        $request->validate([
            'name' => 'required|string|max:255',
            'email' => 'required|email|unique:users,email',
            'password' => 'required|min:6',
        ]);

        $teacher = User::create([
            'name' => $request->name,
            'email' => $request->email,
            'password' => Hash::make($request->password),
            'role' => 'teacher',
        ]);

        return response()->json([
            'message' => 'Teacher created successfully',
            'teacher' => $teacher,
        ], 201);
    }

    // Get all teachers
    public function getTeachers(Request $request)
    {
        // Verify that the authenticated user is an admin
        $admin = $request->user();
        if (!$admin || $admin->role !== 'admin') {
            return response()->json([
                'message' => 'Unauthorized. Admin access required.',
            ], 403);
        }
        
        $teachers = User::where('role', 'teacher')->get();
        return response()->json(['teachers' => $teachers]);
    }

    // Create a new class
    public function createClass(Request $request)
    {
        // Verify that the authenticated user is an admin
        $admin = $request->user();
        if (!$admin || $admin->role !== 'admin') {
            return response()->json([
                'message' => 'Unauthorized. Admin access required.',
            ], 403);
        }
        
        $request->validate([
            'name' => 'required|string|max:255',
            'department' => 'nullable|string|max:255',
            'level' => 'nullable|string|max:255',
        ]);

        $class = Classes::create([
            'name' => $request->name,
            'department' => $request->department,
            'level' => $request->level,
        ]);

        return response()->json([
            'message' => 'Class created successfully',
            'class' => $class,
        ], 201);
    }

    // Get all classes
    public function getClasses(Request $request)
    {
        // Verify that the authenticated user is an admin
        $admin = $request->user();
        if (!$admin || $admin->role !== 'admin') {
            return response()->json([
                'message' => 'Unauthorized. Admin access required.',
            ], 403);
        }
        
        $classes = Classes::withCount('students')->with('teachers')->get();
        return response()->json(['classes' => $classes]);
    }

    // Create a new class with teacher assignment
    public function createClassWithTeacher(Request $request)
    {
        // Verify that the authenticated user is an admin
        $admin = $request->user();
        if (!$admin || $admin->role !== 'admin') {
            return response()->json([
                'message' => 'Unauthorized. Admin access required.',
            ], 403);
        }
        
        $request->validate([
            'name' => 'required|string|max:255',
            'department' => 'nullable|string|max:255',
            'level' => 'nullable|string|max:255',
            'teacher_id' => 'required|exists:users,id',
        ]);

        $teacher = User::findOrFail($request->teacher_id);
        
        if ($teacher->role !== 'teacher') {
            return response()->json([
                'message' => 'User is not a teacher',
            ], 400);
        }

        $class = Classes::create([
            'name' => $request->name,
            'department' => $request->department,
            'level' => $request->level,
        ]);

        // Assign teacher to class
        $teacher->classes()->attach($class->id);

        return response()->json([
            'message' => 'Class created and teacher assigned successfully',
            'class' => $class->load('teachers'),
        ], 201);
    }

    // Assign teacher to class
    public function assignTeacher(Request $request)
    {
        // Verify that the authenticated user is an admin
        $admin = $request->user();
        if (!$admin || $admin->role !== 'admin') {
            return response()->json([
                'message' => 'Unauthorized. Admin access required.',
            ], 403);
        }
        
        $request->validate([
            'teacher_id' => 'required|exists:users,id',
            'class_id' => 'required|exists:classes,id',
        ]);

        $teacher = User::findOrFail($request->teacher_id);
        
        if ($teacher->role !== 'teacher') {
            return response()->json([
                'message' => 'User is not a teacher',
            ], 400);
        }

        $teacher->classes()->syncWithoutDetaching([$request->class_id]);

        return response()->json([
            'message' => 'Teacher assigned to class successfully',
        ]);
    }

    // Create student
    public function createStudent(Request $request)
    {
        // Verify that the authenticated user is an admin
        $admin = $request->user();
        if (!$admin || $admin->role !== 'admin') {
            return response()->json([
                'message' => 'Unauthorized. Admin access required.',
            ], 403);
        }
        
        $request->validate([
            'name' => 'required|string|max:255',
            'email' => 'nullable|email|unique:students,email',
            'class_id' => 'required|exists:classes,id',
        ]);

        $student = Student::create([
            'name' => $request->name,
            'email' => $request->email,
            'class_id' => $request->class_id,
        ]);

        return response()->json([
            'message' => 'Student created successfully',
            'student' => $student,
        ], 201);
    }

    // Get all students
    public function getStudents(Request $request)
    {
        // Verify that the authenticated user is an admin
        $admin = $request->user();
        if (!$admin || $admin->role !== 'admin') {
            return response()->json([
                'message' => 'Unauthorized. Admin access required.',
            ], 403);
        }
        
        $students = Student::with('class')->get();
        
        // Group students by class
        $groupedStudents = [];
        foreach ($students as $student) {
            $classId = $student->class_id;
            if (!isset($groupedStudents[$classId])) {
                $groupedStudents[$classId] = [
                    'class' => $student->class,
                    'students' => []
                ];
            }
            $groupedStudents[$classId]['students'][] = $student;
        }
        
        return response()->json([
            'students' => $students,
            'grouped_students' => array_values($groupedStudents)
        ]);
    }

    // Get overall statistics
    public function getStatistics(Request $request)
    {
        // Verify that the authenticated user is an admin
        $admin = $request->user();
        if (!$admin || $admin->role !== 'admin') {
            return response()->json([
                'message' => 'Unauthorized. Admin access required.',
            ], 403);
        }
        
        $totalTeachers = User::where('role', 'teacher')->count();
        $totalClasses = Classes::count();
        $totalStudents = Student::count();
        
        // Get attendance statistics for today
        $today = Carbon::today();
        $todayAttendance = Attendance::where('date', $today)
            ->select(
                DB::raw('SUM(CASE WHEN status = "present" THEN 1 ELSE 0 END) as present_count'),
                DB::raw('SUM(CASE WHEN status = "absent" THEN 1 ELSE 0 END) as absent_count')
            )
            ->first();
        
        return response()->json([
            'total_teachers' => $totalTeachers,
            'total_classes' => $totalClasses,
            'total_students' => $totalStudents,
            'today_attendance' => $todayAttendance,
        ]);
    }

    // Get attendance report for a specific date range
    public function getAttendanceReport(Request $request)
    {
        // Verify that the authenticated user is an admin
        $admin = $request->user();
        if (!$admin || $admin->role !== 'admin') {
            return response()->json([
                'message' => 'Unauthorized. Admin access required.',
            ], 403);
        }
        
        $request->validate([
            'start_date' => 'required|date',
            'end_date' => 'required|date|after_or_equal:start_date',
            'class_id' => 'nullable|exists:classes,id',
        ]);

        $query = Attendance::whereBetween('date', [$request->start_date, $request->end_date])
            ->with(['student', 'class']);
        
        if ($request->has('class_id')) {
            $query->where('class_id', $request->class_id);
        }
        
        $attendances = $query->get();
        
        $summary = Attendance::whereBetween('date', [$request->start_date, $request->end_date])
            ->when($request->has('class_id'), function($q) use ($request) {
                return $q->where('class_id', $request->class_id);
            })
            ->select('date',
                DB::raw('SUM(CASE WHEN status = "present" THEN 1 ELSE 0 END) as present_count'),
                DB::raw('SUM(CASE WHEN status = "absent" THEN 1 ELSE 0 END) as absent_count')
            )
            ->groupBy('date')
            ->orderBy('date')
            ->get();
        
        return response()->json([
            'attendances' => $attendances,
            'summary' => $summary,
        ]);
    }
}
