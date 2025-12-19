CREATE TABLE Faculty (
    id INT PRIMARY KEY,
    name VARCHAR(255)
);

CREATE TABLE Department (
    id INT PRIMARY KEY,
    name VARCHAR(255),
    supervise_id INT,
    faculty_id INT,
    FOREIGN KEY (faculty_id) REFERENCES Faculty(id)
);

CREATE TABLE Degree (
    id INT PRIMARY KEY,
    name VARCHAR(255),
    dep_id INT,
    FOREIGN KEY (dep_id) REFERENCES Department(id)
);

CREATE TABLE Student (
    id INT PRIMARY KEY,
    name VARCHAR(255),
    email VARCHAR(255),
    Bdate DATE,
    academic_level VARCHAR(100),
    password VARCHAR(255),
    faculty_id INT,
    department_id INT,
    degree_id INT,
    FOREIGN KEY (faculty_id) REFERENCES Faculty(id),
    FOREIGN KEY (department_id) REFERENCES Department(id),
    FOREIGN KEY (degree_id) REFERENCES Degree(id)
);


CREATE TABLE Professor (
    id INT PRIMARY KEY,
    name VARCHAR(255),
    email VARCHAR(255),
    Bdate DATE,
    password VARCHAR(255),
    department_id INT,
    FOREIGN KEY (department_id) REFERENCES Department(id)
);
alter table department add constraint FOREIGN KEY (supervise_id) REFERENCES Professor(id);


CREATE TABLE Course (
    code INT PRIMARY KEY,
    name VARCHAR(255),
    cred_hours INT,
    degree_id INT,
    FOREIGN KEY (degree_id) REFERENCES Degree(id)
);


CREATE TABLE Professor_Course (
    prof_id INT,
    course_id INT,
    PRIMARY KEY (prof_id, course_id),
    FOREIGN KEY (prof_id) REFERENCES Professor(id),
    FOREIGN KEY (course_id) REFERENCES Course(code)
);


CREATE TABLE Student_Course (
    stud_id INT,
    course_id INT,
    PRIMARY KEY (stud_id, course_id),
    FOREIGN KEY (stud_id) REFERENCES Student(id),
    FOREIGN KEY (course_id) REFERENCES Course(code)
);


CREATE TABLE Exam (
    id INT PRIMARY KEY,
    title VARCHAR(255),
    date DATE,
    time TIME,
    duration INT,
    prof_id INT,
    course_id INT,
    FOREIGN KEY (prof_id) REFERENCES Professor(id),
    FOREIGN KEY (course_id) REFERENCES Course(code)
);

CREATE TABLE Student_Exam (
    stud_id INT,
    exam_id INT,
    PRIMARY KEY (stud_id, exam_id),
    FOREIGN KEY (stud_id) REFERENCES Student(id),
    FOREIGN KEY (exam_id) REFERENCES Exam(id)
);


CREATE TABLE Question (
    id INT PRIMARY KEY,
    statement TEXT,
    course_id INT,
    FOREIGN KEY (course_id) REFERENCES Course(code)
);


CREATE TABLE Options (
    question_id INT,
    text VARCHAR(500),
    is_correct BOOLEAN,
    PRIMARY KEY (question_id, text),
    FOREIGN KEY (question_id) REFERENCES Question(id)
);

CREATE TABLE Exam_Question (
    exam_id INT,
    question_id INT,
    PRIMARY KEY (exam_id, question_id),
    FOREIGN KEY (exam_id) REFERENCES Exam(id),
    FOREIGN KEY (question_id) REFERENCES Question(id)
);


alter table Student_Exam 
add marks int;


CREATE TABLE Evaluation (
    stud_id INT,
    course_id INT,
    prof_id INT,
    prof_rate INT,
    prof_eval TEXT,
    course_rate INT,
    course_eval TEXT,
    PRIMARY KEY (stud_id, course_id, prof_id),
    FOREIGN KEY (stud_id) REFERENCES Student(id),
    FOREIGN KEY (course_id) REFERENCES Course(code),
    FOREIGN KEY (prof_id) REFERENCES Professor(id)
);

-- Write a query that enables the students to view their results per course

select student.name, course.name as course, student_exam.marks
from student join student_exam
on student.id = student_exam.stud_id
join exam on exam.id = student_exam.exam_id
join course on exam.course_id = course.code;


-- Write a query that enables the head of department to see evaluation of each course and professor.

select e.*, p.name as prof_name, c.name as course_name
from evaluation e join professor p
on e.prof_id = p.id
join course c on c.code = e.course_id;

-- Write a query that enables you to get top 10 high scores per course

SELECT *
FROM (
    SELECT 
        c.name AS course_name,
        s.name AS student_name,
        se.marks,
        ROW_NUMBER() OVER (PARTITION BY c.name ORDER BY se.marks DESC) AS rn
    FROM student s
    JOIN student_exam se ON s.id = se.stud_id
    JOIN exam e ON e.id = se.exam_id
    JOIN course c ON c.code = e.course_id
) t
WHERE rn <= 10
ORDER BY course_name, marks DESC;

-- Write a query to get the highest evaluation professor from the set of professors teaching the same course

SELECT e.course_id, e.prof_id, AVG(e.prof_rate) AS avg_prof_rate
FROM Evaluation e
GROUP BY e.course_id, e.prof_id
HAVING AVG(e.prof_rate) = (
    SELECT MAX(avg_rate)
    FROM (
        SELECT AVG(e2.prof_rate) AS avg_rate
        FROM Evaluation e2
        WHERE e2.course_id = e.course_id
        GROUP BY e2.prof_id
    ) AS sub
);