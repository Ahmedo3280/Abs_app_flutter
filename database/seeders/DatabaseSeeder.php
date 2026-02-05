<?php

namespace Database\Seeders;

use App\Models\User;
use App\Models\Classes;
use App\Models\Student;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    use WithoutModelEvents;

    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        // Create admin user
        $admin = User::create([
            'name' => 'Admin User',
            'email' => 'admin@example.com',
            'password' => Hash::make('password123'),
            'role' => 'admin',
        ]);

        // Create teachers
        $teacher1 = User::create([
            'name' => 'Ahmed Hassan',
            'email' => 'ahmed@example.com',
            'password' => Hash::make('password123'),
            'role' => 'teacher',
        ]);

        $teacher2 = User::create([
            'name' => 'Fatima Ali',
            'email' => 'fatima@example.com',
            'password' => Hash::make('password123'),
            'role' => 'teacher',
        ]);

        // Create classes
        $class1 = Classes::create([
            'name' => 'Class 1A',
            'department' => 'Science',
            'level' => 'Grade 1',
        ]);

        $class2 = Classes::create([
            'name' => 'Class 2B',
            'department' => 'Mathematics',
            'level' => 'Grade 2',
        ]);

        $class3 = Classes::create([
            'name' => 'Class 3C',
            'department' => 'Arts',
            'level' => 'Grade 3',
        ]);

        // Assign teachers to classes
        $teacher1->classes()->attach([$class1->id, $class2->id]);
        $teacher2->classes()->attach([$class2->id, $class3->id]);

        // Create students for Class 1A
        $studentsClass1 = [
            ['name' => 'Ali Mohammed', 'email' => 'ali@student.com'],
            ['name' => 'Sara Ahmed', 'email' => 'sara@student.com'],
            ['name' => 'Omar Ibrahim', 'email' => 'omar@student.com'],
            ['name' => 'Layla Hassan', 'email' => 'layla@student.com'],
            ['name' => 'Youssef Ali', 'email' => 'youssef@student.com'],
        ];

        foreach ($studentsClass1 as $student) {
            Student::create([
                'name' => $student['name'],
                'email' => $student['email'],
                'class_id' => $class1->id,
            ]);
        }

        // Create students for Class 2B
        $studentsClass2 = [
            ['name' => 'Noor Abdullah', 'email' => 'noor@student.com'],
            ['name' => 'Kareem Hassan', 'email' => 'kareem@student.com'],
            ['name' => 'Aisha Mohammed', 'email' => 'aisha@student.com'],
            ['name' => 'Zainab Ali', 'email' => 'zainab@student.com'],
        ];

        foreach ($studentsClass2 as $student) {
            Student::create([
                'name' => $student['name'],
                'email' => $student['email'],
                'class_id' => $class2->id,
            ]);
        }

        // Create students for Class 3C
        $studentsClass3 = [
            ['name' => 'Hamza Omar', 'email' => 'hamza@student.com'],
            ['name' => 'Maryam Khalid', 'email' => 'maryam@student.com'],
            ['name' => 'Ibrahim Youssef', 'email' => 'ibrahim@student.com'],
        ];

        foreach ($studentsClass3 as $student) {
            Student::create([
                'name' => $student['name'],
                'email' => $student['email'],
                'class_id' => $class3->id,
            ]);
        }
    }
}
