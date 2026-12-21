-- Name: Bhaskar Ranjan
-- Roll Number: RU-25-10383
-- Unit Number: 4
-- Question Number: 4.1
-- Practical Title: Functional Dependency & Candidate-Key Analyzer
-- Platform: PostgreSQL (data model and sample records)

-- Relation:
-- UNIVERSITY_RECORD(Student_ID, Student_Name, Dept_ID, Dept_Name,
-- Course_ID, Course_Name, Faculty_ID, Faculty_Name, Grade)
--
-- Assumed functional dependencies:
-- Student_ID -> Student_Name, Dept_ID
-- Dept_ID -> Dept_Name
-- Course_ID -> Course_Name, Faculty_ID
-- Faculty_ID -> Faculty_Name
-- (Student_ID, Course_ID) -> Grade
--
-- Candidate key: (Student_ID, Course_ID)
-- The closure of this pair contains every attribute in the relation.
-- Neither Student_ID nor Course_ID alone determines all attributes.

DROP TABLE IF EXISTS University_Record;
CREATE TABLE University_Record (
    student_id INT NOT NULL,
    student_name VARCHAR(60) NOT NULL,
    dept_id INT NOT NULL,
    dept_name VARCHAR(50) NOT NULL,
    course_id INT NOT NULL,
    course_name VARCHAR(60) NOT NULL,
    faculty_id INT NOT NULL,
    faculty_name VARCHAR(60) NOT NULL,
    grade CHAR(2),
    PRIMARY KEY (student_id, course_id)
);

INSERT INTO University_Record VALUES
(101, 'Aarav', 1, 'CSE', 201, 'DBMS', 11, 'Prof. Sharma', 'A'),
(101, 'Aarav', 1, 'CSE', 202, 'Java', 12, 'Prof. Verma', 'B'),
(102, 'Diya', 1, 'CSE', 201, 'DBMS', 11, 'Prof. Sharma', 'A'),
(103, 'Rohan', 2, 'IT', 203, 'Python', 13, 'Prof. Rao', 'B');

SELECT * FROM University_Record ORDER BY student_id, course_id;

-- Partial dependencies (on part of composite key):
-- Student_ID -> Student_Name, Dept_ID, Dept_Name
-- Course_ID -> Course_Name, Faculty_ID, Faculty_Name
-- Transitive dependencies:
-- Student_ID -> Dept_ID -> Dept_Name
-- Course_ID -> Faculty_ID -> Faculty_Name
--
-- A normalized design would separate Student, Department, Course,
-- Faculty and Enrollment tables. See README_Unit_4.md.
