-- Row-level security: user B must not be able to read, change, delete or point at user A's
-- data. Run with tool/test_db.ps1. Prints one "ok" / "not ok" line per check.
begin;

create schema tests;
grant usage on schema tests to public;

-- ok / not ok line for a condition.
create function tests.check(pass boolean, what text) returns text language sql as
  $$ select case when pass then 'ok - ' else 'not ok - ' end || what $$;

-- Rows a statement touched, run as the current role (security invoker).
create function tests.affected(stmt text) returns int language plpgsql as $$
declare n int;
begin execute stmt; get diagnostics n = row_count; return n; end $$;

-- True when the statement is refused (an RLS check, a privilege or a constraint).
create function tests.refused(stmt text) returns boolean language plpgsql as $$
begin execute stmt; return false; exception when others then return true; end $$;

-- Signs in as a user for the rest of the transaction (both claim forms Supabase uses).
create function tests.login(uid uuid) returns void language sql as $$
  select set_config('request.jwt.claim.sub', uid::text, true),
         set_config('request.jwt.claims', json_build_object('sub', uid, 'role', 'authenticated')::text, true);
$$;
grant execute on all functions in schema tests to public;

-- Two users. A has one of everything.
insert into auth.users (id, email) values
  ('aaaaaaaa-0000-0000-0000-000000000000', 'a@test.local'),
  ('bbbbbbbb-0000-0000-0000-000000000000', 'b@test.local');
insert into public.profiles (user_id, age) values ('aaaaaaaa-0000-0000-0000-000000000000', '30');
insert into public.vehicles (id, user_id, make, model, year, mileage) values
  ('a1000000-0000-0000-0000-000000000000', 'aaaaaaaa-0000-0000-0000-000000000000', 'Honda', 'Jazz', 2015, 120000),
  ('b1000000-0000-0000-0000-000000000000', 'bbbbbbbb-0000-0000-0000-000000000000', 'Ford', 'Fiesta', 2018, 60000);
insert into public.tasks (id, user_id, vehicle_id, vehicle_name, task, mileage, due_date) values
  ('a2000000-0000-0000-0000-000000000000', 'aaaaaaaa-0000-0000-0000-000000000000',
   'a1000000-0000-0000-0000-000000000000', 'Jazz', 'Oil change', 121000, now());
insert into public.service_logs (user_id, vehicle_id, vehicle_name, task, mileage, due_date) values
  ('aaaaaaaa-0000-0000-0000-000000000000', 'a1000000-0000-0000-0000-000000000000', 'Jazz', 'Brakes', 110000, now());
insert into public.log_entries (id, user_id, vehicle_id, kind, amount) values
  ('a3000000-0000-0000-0000-000000000000', 'aaaaaaaa-0000-0000-0000-000000000000',
   'a1000000-0000-0000-0000-000000000000', 'bill', 40);
insert into public.renewals (user_id, vehicle_id, title, due_date) values
  ('aaaaaaaa-0000-0000-0000-000000000000', 'a1000000-0000-0000-0000-000000000000', 'MOT', current_date);
insert into storage.objects (bucket_id, name) values
  ('receipts', 'aaaaaaaa-0000-0000-0000-000000000000/a3.jpg'),
  ('documents', 'aaaaaaaa-0000-0000-0000-000000000000/mot.jpg');

-- Signed out: nothing visible.
set local role anon;
select tests.check(tests.refused('select 1 from public.vehicles') or not exists (select 1 from public.vehicles), 'signed out sees no cars');
select tests.check(tests.refused('select public.delete_user()'), 'signed out cannot call delete_user');
reset role;

-- Signed in as B.
set local role authenticated;
select tests.login('bbbbbbbb-0000-0000-0000-000000000000');

select tests.check(not exists (select 1 from public.profiles where user_id <> auth.uid()), 'B sees no other profiles');
select tests.check((select count(*) from public.vehicles) = 1, 'B sees only their own car');
select tests.check(not exists (select 1 from public.tasks), 'B sees no other jobs');
select tests.check(not exists (select 1 from public.service_logs), 'B sees no other service history');
select tests.check(not exists (select 1 from public.log_entries), 'B sees no other Log entries');
select tests.check(not exists (select 1 from public.renewals), 'B sees no other renewals');

select tests.check(tests.affected(format('update public.%I set user_id = user_id', t)) = 0, 'B cannot change A''s ' || t)
  from unnest(array['profiles', 'tasks', 'service_logs', 'log_entries', 'renewals']) t;
select tests.check(tests.affected('update public.vehicles set make = ''X'' where user_id <> auth.uid()') = 0, 'B cannot change A''s vehicles');
select tests.check(tests.affected(format('delete from public.%I where user_id <> auth.uid()', t)) = 0, 'B cannot delete A''s ' || t)
  from unnest(array['profiles', 'vehicles', 'tasks', 'service_logs', 'log_entries', 'renewals']) t;

select tests.check(tests.refused($$insert into public.vehicles (user_id, make, model, year, mileage)
  values ('aaaaaaaa-0000-0000-0000-000000000000', 'X', 'Y', 2020, 1)$$), 'B cannot create a car owned by A');
select tests.check(tests.refused($$update public.vehicles set user_id = 'aaaaaaaa-0000-0000-0000-000000000000'
  where id = 'b1000000-0000-0000-0000-000000000000'$$), 'B cannot hand their car to A');

-- Pointing B's own rows at A's data. Foreign keys skip row-level security, so the
-- schema itself has to refuse these.
select tests.check(tests.refused($$insert into public.tasks (vehicle_id, vehicle_name, task, mileage, due_date)
  values ('a1000000-0000-0000-0000-000000000000', 'x', 'x', 1, now())$$), 'B cannot add a job to A''s car');
select tests.check(tests.refused($$insert into public.service_logs (vehicle_id, vehicle_name, task, mileage, due_date)
  values ('a1000000-0000-0000-0000-000000000000', 'x', 'x', 1, now())$$), 'B cannot add service history to A''s car');
select tests.check(tests.refused($$insert into public.log_entries (vehicle_id, kind, amount)
  values ('a1000000-0000-0000-0000-000000000000', 'fuel', 1)$$), 'B cannot log a cost on A''s car');
select tests.check(tests.refused($$insert into public.renewals (vehicle_id, title, due_date)
  values ('a1000000-0000-0000-0000-000000000000', 'x', current_date)$$), 'B cannot add a renewal to A''s car');
select tests.check(tests.refused($$insert into public.renewals (title, due_date, bill_id)
  values ('x', current_date, 'a3000000-0000-0000-0000-000000000000')$$), 'B cannot link a renewal to A''s bill');

-- B's own everyday use still works under those rules.
select tests.check(not tests.refused($$insert into public.tasks (vehicle_id, vehicle_name, task, mileage, due_date)
  values ('b1000000-0000-0000-0000-000000000000', 'Fiesta', 'Tyres', 61000, now())$$), 'B can add a job to their own car');
select tests.check(not tests.refused($$insert into public.log_entries (id, vehicle_id, kind, amount)
  values ('b3000000-0000-0000-0000-000000000000', 'b1000000-0000-0000-0000-000000000000', 'bill', 30)$$), 'B can log a cost on their own car');
select tests.check(not tests.refused($$insert into public.renewals (id, vehicle_id, title, due_date, bill_id)
  values ('b4000000-0000-0000-0000-000000000000', 'b1000000-0000-0000-0000-000000000000', 'Insurance', current_date,
          'b3000000-0000-0000-0000-000000000000')$$), 'B can link a renewal to their own bill');
select tests.check(not tests.refused($$insert into public.renewals (title, due_date) values ('Licence', current_date)$$),
  'B can add a personal renewal with no car');
delete from public.log_entries where id = 'b3000000-0000-0000-0000-000000000000';
select tests.check((select bill_id is null from public.renewals where id = 'b4000000-0000-0000-0000-000000000000'),
  'deleting a bill unlinks its renewal and keeps it');
delete from public.vehicles where id = 'b1000000-0000-0000-0000-000000000000';
select tests.check(not exists (select 1 from public.tasks) and not exists (select 1 from public.renewals where vehicle_id is not null),
  'deleting a car removes its jobs and renewals');

-- Functions.
select public.complete_task('a2000000-0000-0000-0000-000000000000');
select public.delete_user();

-- Photos.
select tests.check(not exists (select 1 from storage.objects), 'B sees none of A''s photos');
select tests.check(tests.refused(format($$insert into storage.objects (bucket_id, name) values (%L, 'aaaaaaaa-0000-0000-0000-000000000000/x.jpg')$$, b)),
  'B cannot upload into A''s ' || b || ' folder') from unnest(array['receipts', 'documents']) b;
select tests.check(tests.affected('delete from storage.objects') = 0, 'B cannot delete A''s photos');
select tests.check(tests.affected('update storage.objects set name = name') = 0, 'B cannot overwrite A''s photos');
select tests.check(not tests.refused($$insert into storage.objects (bucket_id, name) values ('receipts', 'bbbbbbbb-0000-0000-0000-000000000000/b.jpg')$$),
  'B can upload into their own folder');
reset role;

-- Back as admin: A's data survived everything B tried.
select tests.check(exists (select 1 from public.tasks where id = 'a2000000-0000-0000-0000-000000000000'), 'complete_task by B leaves A''s job alone');
select tests.check(exists (select 1 from auth.users where email = 'a@test.local'), 'delete_user by B leaves A''s account');
select tests.check(not exists (select 1 from auth.users where email = 'b@test.local'), 'delete_user removes B');
select tests.check((select count(*) from public.vehicles where user_id = 'aaaaaaaa-0000-0000-0000-000000000000') = 1
  and (select count(*) from public.renewals) = 1 and (select count(*) from public.log_entries) = 1, 'A keeps every row');

rollback;
