DROP INDEX IF EXISTS "idx_enrollments_student_id";
DROP INDEX IF EXISTS "idx_enrollments_course_id";
DROP INDEX IF EXISTS "idx_courses_semester_department_number";
DROP INDEX IF EXISTS "idx_courses_semester_title";
DROP INDEX IF EXISTS "idx_satisfies_course_id";
DROP INDEX IF EXISTS "idx_satisfies_requirement_id";

CREATE INDEX "idx_enrollments_student_id"
ON "enrollments"("student_id");

CREATE INDEX "idx_enrollments_course_id"
ON "enrollments"("course_id");

CREATE INDEX "idx_courses_semester_department_number"
ON "courses"("semester", "department", "number");

CREATE INDEX "idx_courses_semester_title"
ON "courses"("semester", "title");

CREATE INDEX "idx_satisfies_course_id"
ON "satisfies"("course_id");

CREATE INDEX "idx_satisfies_requirement_id"
ON "satisfies"("requirement_id");
