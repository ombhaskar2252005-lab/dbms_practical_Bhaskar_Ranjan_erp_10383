-- Name: Bhaskar Ranjan
-- Roll Number: RU-25-10383
-- Unit Number: 2
-- Question Number: 2.3
-- Practical Title: Relational Algebra Query Workbench
-- Platform: PostgreSQL (SQL equivalents of relational algebra)

DROP TABLE IF EXISTS Enrollment, Course, Student, Department CASCADE;

CREATE TABLE Department (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL
);
CREATE TABLE Student (
    student_id INT PRIMARY KEY,
    student_name VARCHAR(60) NOT NULL,
    dept_id INT REFERENCES Department(dept_id)
);
CREATE TABLE Course (
    course_id INT PRIMARY KEY,
    title VARCHAR(60) NOT NULL,
    dept_id INT REFERENCES Department(dept_id)
);
CREATE TABLE Enrollment (
    student_id INT REFERENCES Student(student_id),
    course_id INT REFERENCES Course(course_id),
    grade CHAR(2),
    PRIMARY KEY (student_id, course_id)
);

INSERT INTO Department VALUES (1, 'CSE'), (2, 'IT');
INSERT INTO Student VALUES
(101, 'Asha', 1), (102, 'Rohan', 1), (103, 'Mira', 2);
INSERT INTO Course VALUES
(201, 'DBMS', 1), (202, 'Java', 1), (203, 'Networks', 2);
INSERT INTO Enrollment VALUES
(101, 201, 'A'), (101, 202, 'B'), (102, 201, 'B'), (103, 203, 'A');

-- 1. Students of the CSE department (selection + join).
SELECT s.student_id, s.student_name
FROM Student s JOIN Department d ON s.dept_id = d.dept_id
WHERE d.dept_name = 'CSE';

-- 2. Students enrolled in DBMS.
SELECT DISTINCT s.student_id, s.student_name
FROM Student s
JOIN Enrollment e ON s.student_id = e.student_id
JOIN Course c ON e.course_id = c.course_id
WHERE c.title = 'DBMS';

-- 3. Courses with no enrolments.
SELECT c.course_id, c.title
FROM Course c
LEFT JOIN Enrollment e ON c.course_id = e.course_id
WHERE e.course_id IS NULL;

-- 4. Students enrolled in every course offered by CSE (division).
SELECT s.student_id, s.student_name
FROM Student s
WHERE NOT EXISTS (
    SELECT 1 FROM Course c
    WHERE c.dept_id = 1
      AND NOT EXISTS (
          SELECT 1 FROM Enrollment e
          WHERE e.student_id = s.student_id
            AND e.course_id = c.course_id
      )
);

-- 5. Students enrolled in either DBMS or Java (union).
SELECT s.student_id, s.student_name
FROM Student s JOIN Enrollment e ON s.student_id = e.student_id
WHERE e.course_id = 201
UNION
SELECT s.student_id, s.student_name
FROM Student s JOIN Enrollment e ON s.student_id = e.student_id
WHERE e.course_id = 202;

-- Relational algebra notation is explained in README_Unit_2.md.
