sql
-- ==function== talaba yoshi hisoblash

create or replace function get_student_age(birth_date date)
returns int as $$
begin
    return extract(year from age(current_date, birth_date));
end;
$$ language plpgsql;
--
select name, get_student_age(birth_date) as yosh
from students;


-- ==procedure== talabalarni kursga ro'yxatga qo'yish

create or replace procedure enroll_student(p_student_id int, p_course_id int)
as $$
begin
    insert into enrollments (student_id, course_id)
    values (p_student_id, p_course_id);
end;
$$ language plpgsql;

--
call enroll_student(1, 2);


-- ==trigger== talaba bahosi o'zgarganda xabar yuborish

create table if not exists notifications (
    id serial primary key,
    message text,
    created_at timestamp default now()
);

create or replace function notify_grade_drop()
returns trigger as $$
begin
    if new.grade < old.grade then
        insert into notifications(message)
        values ('sizlik baho pastlashdi');
    end if;
    return new;
end;
$$ language plpgsql;

create trigger grade_drop_trigger
after update on enrollments
for each row
execute function notify_grade_drop();


-- ==function= talaba bahosi hisoblash

create or replace function get_student_avg_grade(p_student_id int)
returns numeric as $$
declare
    avg_grade numeric;
begin
    select avg(grade) into avg_grade
    from enrollments
    where student_id = p_student_id;

    return avg_grade;
end;
$$ language plpgsql;

-- 
select name, get_student_avg_grade(student_id) as ortacha_baho
from students;


-- ==trigger== kursga ro'yxatdan o'tgan talabalarni tekshirish

create or replace function check_duplicate_enrollment()
returns trigger as $$
begin
    if exists (
        select 1 from enrollments
        where student_id = new.student_id
          and course_id = new.course_id
    ) then
        raise exception 'bu talaba allaqachon ushbu kursga yozilgan!';
    end if;
    return new;
end;
$$ language plpgsql;

create trigger prevent_duplicate_enrollment
before insert on enrollments
for each row
execute function check_duplicate_enrollment();

