-- Name: Bhaskar Ranjan
-- Roll Number: RU-25-10383
-- Unit Number: 3
-- Question Number: 3.1
-- Practical Title: Academic Records - DDL, DML & Constraints
-- Platform: PostgreSQL

DROP TABLE IF EXISTS Enrollment, Course, Faculty, Student, Department CASCADE;

CREATE TABLE Department (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50) UNIQUE NOT NULL
);
CREATE TABLE Student (
    student_id INT PRIMARY KEY,
    student_name VARCHAR(60) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    dept_id INT REFERENCES Department(dept_id),
    semester INT CHECK (semester BETWEEN 1 AND 8)
);
CREATE TABLE Faculty (
    faculty_id INT PRIMARY KEY,
    faculty_name VARCHAR(60) NOT NULL,
    dept_id INT REFERENCES Department(dept_id)
);
CREATE TABLE Course (
    course_id INT PRIMARY KEY,
    course_name VARCHAR(60) NOT NULL,
    faculty_id INT REFERENCES Faculty(faculty_id),
    credits INT CHECK (credits BETWEEN 1 AND 6)
);
CREATE TABLE Enrollment (
    enrollment_id INT PRIMARY KEY,
    student_id INT REFERENCES Student(student_id),
    course_id INT REFERENCES Course(course_id),
    grade CHAR(2),
    UNIQUE (student_id, course_id)
);

INSERT INTO Department VALUES
(1, 'CSE'), (2, 'IT'), (3, 'ECE');

INSERT INTO Student VALUES
(101, 'Aarav', 'aarav@college.edu', 1, 3),
(102, 'Diya', 'diya@college.edu', 1, 3),
(103, 'Rohan', 'rohan@college.edu', 2, 2),
(104, 'Mira', 'mira@college.edu', 2, 2),
(105, 'Kabir', 'kabir@college.edu', 3, 4),
(106, 'Isha', 'isha@college.edu', 3, 4),
(107, 'Nikhil', 'nikhil@college.edu', 1, 3),
(108, 'Sara', 'sara@college.edu', 2, 2);

INSERT INTO Faculty VALUES
(11, 'Prof. Sharma', 1),
(12, 'Prof. Verma', 2),
(13, 'Prof. Rao', 3),
(14, 'Prof. Das', 1);

INSERT INTO Course VALUES
(201, 'DBMS', 11, 4),
(202, 'Java', 14, 4),
(203, 'Python', 12, 3),
(204, 'Networks', 13, 3),
(205, 'Statistics', 11, 3),
(206, 'Web Technology', 12, 3);

INSERT INTO Enrollment VALUES
(1,101,201,'A'), (2,101,202,'B'), (3,102,201,'A'),
(4,103,203,'B'), (5,104,203,'A'), (6,105,204,'B'),
(7,106,204,'A'), (8,107,205,'B'), (9,108,206,'A'),
(10,102,202,'B'), (11,103,206,'A'), (12,104,206,'B');

-- ALTER example: add a column.
ALTER TABLE Student ADD COLUMN phone VARCHAR(15);

-- UPDATE example.
UPDATE Student SET phone = '9000000101' WHERE student_id = 101;

-- DELETE example: delete an unused student safely (no enrollment exists).
INSERT INTO Student VALUES (109, 'Temporary', 'temp@college.edu', 1, 1, NULL);
DELETE FROM Student WHERE student_id = 109;

-- Required record counts.
SELECT 'Students' AS table_name, COUNT(*) AS total FROM Student
UNION ALL SELECT 'Departments', COUNT(*) FROM Department
UNION ALL SELECT 'Faculty', COUNT(*) FROM Faculty
UNION ALL SELECT 'Courses', COUNT(*) FROM Course
UNION ALL SELECT 'Enrollments', COUNT(*) FROM Enrollment;

-- Constraint demonstration (run separately; expected to fail):
-- INSERT INTO Student VALUES (110, 'Bad Student', 'bad@college.edu', 99, 3, NULL);
-- Department 99 does not exist, so the foreign key rejects this row.
