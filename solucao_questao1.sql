-- Criação das tabelas
CREATE TABLE schools (
    id int PRIMARY KEY,
    name text
);

CREATE TABLE courses (
    id int PRIMARY KEY,
    name text,
    price numeric,
    school_id int REFERENCES schools(id)
);

CREATE TABLE students (
    id int PRIMARY KEY,
    name text,
    enrolled_at date,
    course_id int REFERENCES courses(id)
);

-- Inserir dados de exemplo
INSERT INTO schools VALUES 
(1, 'Escola A'),
(2, 'Escola B');

INSERT INTO courses VALUES 
(1, 'Data Science', 1000, 1),
(2, 'Data Analytics', 800, 1),
(3, 'Data Engineering', 900, 2),
(4, 'Python Programming', 600, 1);

INSERT INTO students VALUES 
(1, 'João', '2024-01-01', 1),
(2, 'Maria', '2024-01-01', 1),
(3, 'Pedro', '2024-01-02', 2),
(4, 'Ana', '2024-01-02', 3),
(5, 'Carlos', '2024-01-03', 1),
(6, 'Julia', '2024-01-03', 2),
(7, 'Lucas', '2024-01-04', 3),
(8, 'Beatriz', '2024-01-04', 4);

-- Questão 1.a
-- Consulta para obter quantidade de alunos e valor total por escola e dia
SELECT 
    sch.name as school_name,
    s.enrolled_at as enrollment_date,
    COUNT(s.id) as students_count,
    SUM(c.price) as total_revenue
FROM students s
JOIN courses c ON s.course_id = c.id
JOIN schools sch ON c.school_id = sch.id
WHERE c.name ILIKE 'data%'
GROUP BY sch.name, s.enrolled_at
ORDER BY s.enrolled_at DESC;

-- Questão 1.b
-- Consulta para obter soma acumulada e médias móveis
WITH daily_enrollments AS (
    SELECT 
        sch.name as school_name,
        s.enrolled_at as enrollment_date,
        COUNT(s.id) as students_count
    FROM students s
    JOIN courses c ON s.course_id = c.id
    JOIN schools sch ON c.school_id = sch.id
    WHERE c.name ILIKE 'data%'
    GROUP BY sch.name, s.enrolled_at
),
calculations AS (
    SELECT 
        school_name,
        enrollment_date,
        students_count,
        SUM(students_count) OVER (
            PARTITION BY school_name 
            ORDER BY enrollment_date
        ) as cumulative_sum,
        AVG(students_count) OVER (
            PARTITION BY school_name 
            ORDER BY enrollment_date
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ) as moving_avg_7d,
        AVG(students_count) OVER (
            PARTITION BY school_name 
            ORDER BY enrollment_date
            ROWS BETWEEN 29 PRECEDING AND CURRENT ROW
        ) as moving_avg_30d
    FROM daily_enrollments
)
SELECT 
    school_name,
    enrollment_date,
    students_count,
    cumulative_sum,
    ROUND(moving_avg_7d, 2) as moving_avg_7d,
    ROUND(moving_avg_30d, 2) as moving_avg_30d
FROM calculations
ORDER BY school_name, enrollment_date DESC; 