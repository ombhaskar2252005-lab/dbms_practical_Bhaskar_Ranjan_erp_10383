-- Name: Bhaskar Ranjan
-- Roll Number: RU-25-10383
-- Unit Number: 2
-- Question Number: 2.2
-- Practical Title: Relational Model, Keys & Integrity Constraints
-- Platform: PostgreSQL

DROP TABLE IF EXISTS Student_Response, Question, Exam, Subject, Student CASCADE;

CREATE TABLE Student (
    student_id INT PRIMARY KEY,
    student_name VARCHAR(60) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE Subject (
    subject_id INT PRIMARY KEY,
    subject_name VARCHAR(60) UNIQUE NOT NULL
);

CREATE TABLE Exam (
    exam_id INT PRIMARY KEY,
    subject_id INT NOT NULL REFERENCES Subject(subject_id),
    exam_date DATE NOT NULL
);

CREATE TABLE Question (
    question_id INT PRIMARY KEY,
    exam_id INT NOT NULL REFERENCES Exam(exam_id),
    question_text VARCHAR(300) NOT NULL,
    marks INT NOT NULL CHECK (marks > 0)
);

CREATE TABLE Student_Response (
    student_id INT REFERENCES Student(student_id),
    question_id INT REFERENCES Question(question_id),
    response_text VARCHAR(500),
    score INT CHECK (score >= 0),
    PRIMARY KEY (student_id, question_id)
);

INSERT INTO Student VALUES
(1, 'Aarav', 'aarav@example.com'),
(2, 'Diya', 'diya@example.com');

INSERT INTO Subject VALUES
(10, 'DBMS'),
(20, 'Python');

INSERT INTO Exam VALUES
(100, 10, '2026-12-22'),
(200, 20, '2026-12-23');

INSERT INTO Question VALUES
(1001, 100, 'Define a primary key.', 5),
(1002, 100, 'What is normalization?', 5),
(2001, 200, 'What is a Python list?', 5);

INSERT INTO Student_Response VALUES
(1, 1001, 'A key that uniquely identifies a row.', 5),
(1, 1002, 'Organizing data to reduce redundancy.', 4),
(2, 1001, 'A unique identifier for each row.', 5);

SELECT s.student_name, q.question_id, sr.score
FROM Student_Response sr
JOIN Student s ON sr.student_id = s.student_id
JOIN Question q ON sr.question_id = q.question_id
ORDER BY s.student_id, q.question_id;

-- Invalid examples (run separately to observe constraint errors):
-- INSERT INTO Student VALUES (1, 'Duplicate ID', 'other@example.com');
-- Fails because student_id is a duplicate primary key.
-- INSERT INTO Student_Response VALUES (99, 1001, 'Answer', 3);
-- Fails because student_id 99 does not exist (foreign key).
