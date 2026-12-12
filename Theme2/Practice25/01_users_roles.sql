-- Практична робота 2.5
-- Створення ролей і користувачів та надання мінімально необхідних прав.
-- Запускати після підключення саме до навчальної БД practice_23.
-- Паролі задавайте окремо через psql: \\password db_admin_user тощо.
-- Не зберігайте паролі у GitHub або SQL-файлах.

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'db_admin') THEN
        CREATE ROLE db_admin NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'db_operator') THEN
        CREATE ROLE db_operator NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'db_reader') THEN
        CREATE ROLE db_reader NOLOGIN;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'db_admin_user') THEN
        CREATE ROLE db_admin_user LOGIN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'db_operator_user') THEN
        CREATE ROLE db_operator_user LOGIN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'db_reader_user') THEN
        CREATE ROLE db_reader_user LOGIN;
    END IF;
END
$$;

-- Ролі групують права; користувачі отримують їх через членство.
GRANT db_admin TO db_admin_user;
GRANT db_operator TO db_operator_user;
GRANT db_reader TO db_reader_user;

-- Права на підключення до навчальної БД.
GRANT CONNECT ON DATABASE practice_23 TO db_admin, db_operator, db_reader;

-- Права на схему public.
GRANT USAGE ON SCHEMA public TO db_operator, db_reader;
GRANT USAGE, CREATE ON SCHEMA public TO db_admin;

-- Адміністратор має повні права на наявні таблиці та послідовності схеми.
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO db_admin;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO db_admin;

-- Оператор може читати та змінювати дані, але не керує структурою БД.
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO db_operator;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO db_operator;

-- Читач має лише SELECT.
GRANT SELECT ON ALL TABLES IN SCHEMA public TO db_reader;

-- Права на об'єкти, які будуть створені надалі поточним власником.
ALTER DEFAULT PRIVILEGES IN SCHEMA public
    GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO db_operator;
ALTER DEFAULT PRIVILEGES IN SCHEMA public
    GRANT SELECT ON TABLES TO db_reader;
ALTER DEFAULT PRIVILEGES IN SCHEMA public
    GRANT USAGE, SELECT ON SEQUENCES TO db_operator;

-- Перевірка створених ролей та членства.
SELECT r.rolname AS role_name, r.rolcanlogin AS can_login
FROM pg_roles r
WHERE r.rolname IN (
    'db_admin', 'db_operator', 'db_reader',
    'db_admin_user', 'db_operator_user', 'db_reader_user'
)
ORDER BY r.rolname;

SELECT
    member.rolname AS user_name,
    granted.rolname AS granted_role
FROM pg_auth_members m
JOIN pg_roles granted ON granted.oid = m.roleid
JOIN pg_roles member ON member.oid = m.member
WHERE granted.rolname IN ('db_admin', 'db_operator', 'db_reader')
ORDER BY member.rolname;

-- Після виконання у psql задайте паролі інтерактивно:
-- \\password db_admin_user
-- \\password db_operator_user
-- \\password db_reader_user
