-- Kursxona (o'quv markazi) ma'lumotlar bazasi — PostgreSQL

CREATE TABLE teachers (
    id          SERIAL PRIMARY KEY,
    full_name   VARCHAR(150) NOT NULL,
    phone       VARCHAR(20)  NOT NULL UNIQUE,
    email       VARCHAR(100) UNIQUE,
    specialty   VARCHAR(100),
    hired_at    DATE DEFAULT CURRENT_DATE,
    is_active   BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE students (
    id          SERIAL PRIMARY KEY,
    full_name   VARCHAR(150) NOT NULL,
    birth_date  DATE,
    phone       VARCHAR(20)  NOT NULL,
    parent_phone VARCHAR(20),
    address     VARCHAR(255),
    created_at  TIMESTAMP NOT NULL DEFAULT NOW(),
    is_active   BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE courses (
    id              SERIAL PRIMARY KEY,
    name            VARCHAR(100) NOT NULL UNIQUE,
    description     TEXT,
    duration_months SMALLINT NOT NULL CHECK (duration_months > 0),
    price           NUMERIC(12,2) NOT NULL CHECK (price >= 0)
);

CREATE TABLE rooms (
    id        SERIAL PRIMARY KEY,
    name      VARCHAR(50) NOT NULL UNIQUE,
    capacity  SMALLINT NOT NULL CHECK (capacity > 0)
);

CREATE TABLE groups (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    course_id   INT NOT NULL REFERENCES courses(id)  ON DELETE RESTRICT,
    teacher_id  INT NOT NULL REFERENCES teachers(id) ON DELETE RESTRICT,
    room_id     INT REFERENCES rooms(id) ON DELETE SET NULL,
    days        VARCHAR(30) NOT NULL,          -- masalan: 'Du-Chor-Ju'
    start_time  TIME NOT NULL,
    end_time    TIME NOT NULL,
    start_date  DATE NOT NULL,
    end_date    DATE,
    status      VARCHAR(20) NOT NULL DEFAULT 'active'
                CHECK (status IN ('planned','active','finished')),
    CHECK (end_time > start_time)
);

CREATE TABLE enrollments (
    id          SERIAL PRIMARY KEY,
    student_id  INT NOT NULL REFERENCES students(id) ON DELETE CASCADE,
    group_id    INT NOT NULL REFERENCES groups(id)   ON DELETE CASCADE,
    enrolled_at DATE NOT NULL DEFAULT CURRENT_DATE,
    status      VARCHAR(20) NOT NULL DEFAULT 'active'
                CHECK (status IN ('active','left','graduated')),
    UNIQUE (student_id, group_id)
);

CREATE TABLE payments (
    id            SERIAL PRIMARY KEY,
    enrollment_id INT NOT NULL REFERENCES enrollments(id) ON DELETE CASCADE,
    amount        NUMERIC(12,2) NOT NULL CHECK (amount > 0),
    method        VARCHAR(20) NOT NULL DEFAULT 'cash'
                  CHECK (method IN ('cash','card','transfer')),
    paid_for      DATE NOT NULL,               -- qaysi oy uchun
    paid_at       TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE lessons (
    id          SERIAL PRIMARY KEY,
    group_id    INT NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    lesson_date DATE NOT NULL,
    topic       VARCHAR(200),
    UNIQUE (group_id, lesson_date)
);

CREATE TABLE attendance (
    id         SERIAL PRIMARY KEY,
    lesson_id  INT NOT NULL REFERENCES lessons(id)  ON DELETE CASCADE,
    student_id INT NOT NULL REFERENCES students(id) ON DELETE CASCADE,
    status     VARCHAR(10) NOT NULL DEFAULT 'present'
               CHECK (status IN ('present','absent','late')),
    grade      SMALLINT CHECK (grade BETWEEN 0 AND 100),
    UNIQUE (lesson_id, student_id)
);

-- Indekslar
CREATE INDEX idx_groups_course      ON groups(course_id);
CREATE INDEX idx_groups_teacher     ON groups(teacher_id);
CREATE INDEX idx_enroll_student     ON enrollments(student_id);
CREATE INDEX idx_enroll_group       ON enrollments(group_id);
CREATE INDEX idx_payments_enroll    ON payments(enrollment_id);
CREATE INDEX idx_attendance_student ON attendance(student_id);
