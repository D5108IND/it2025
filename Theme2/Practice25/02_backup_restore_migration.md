# Резервне копіювання, відновлення та міграція PostgreSQL

Усі команди нижче виконуються в терміналі VS Code / PowerShell / Terminal, а не у вікні SQL Editor. Потрібні утиліти PostgreSQL Client Tools: `pg_dump`, `pg_restore`, `psql`.

## 1. Підготовка

Перевірте доступність утиліт:

```bash
pg_dump --version
pg_restore --version
psql --version
```

Не передавайте пароль через параметр командного рядка та не додавайте його до репозиторію. Використовуйте інтерактивний запит пароля або захищений файл конфігурації PostgreSQL `.pgpass` / `pgpass.conf`.

## 2. Резервна копія у custom format

Приклад для навчальної бази `practice_23` на локальному сервері:

```bash
pg_dump -h localhost -p 5432 -U postgres -d practice_23 -F c -b -v -f practice_23_backup.dump
```

Параметри: `-F c` — custom format; `-b` — включити великі об'єкти; `-v` — докладний журнал; `-f` — файл результату.

## 3. Перегляд вмісту резервної копії

```bash
pg_restore -l practice_23_backup.dump
```

Переконайтеся, що у списку є очікувані таблиці, схеми та інші об'єкти.

## 4. Відновлення в окрему тестову БД

Спочатку створіть порожню базу:

```bash
createdb -h localhost -p 5432 -U postgres practice_23_restore
```

Потім відновіть копію:

```bash
pg_restore -h localhost -p 5432 -U postgres -d practice_23_restore -v practice_23_backup.dump
```

Перевірте результат:

```bash
psql -h localhost -p 5432 -U postgres -d practice_23_restore -c "\\dt"
psql -h localhost -p 5432 -U postgres -d practice_23_restore -c "SELECT COUNT(*) FROM units;"
```

Відновлення виконується в окрему БД, щоб не перезаписати робочу.

## 5. Логічне резервне копіювання у SQL

```bash
pg_dump -h localhost -p 5432 -U postgres -d practice_23 -F p -f practice_23_backup.sql
```

Відновлення plain SQL-файлу:

```bash
createdb -h localhost -p 5432 -U postgres practice_23_from_sql
psql -h localhost -p 5432 -U postgres -d practice_23_from_sql -v ON_ERROR_STOP=1 -f practice_23_backup.sql
```

## 6. Міграція між серверами

Міграція через проміжний файл:

1. На старому сервері створіть custom backup командою з розділу 2, вказавши адресу старого сервера.
2. Безпечно перенесіть файл `practice_23_backup.dump` на новий сервер.
3. На новому сервері створіть порожню БД з потрібним кодуванням та власником.
4. Виконайте `pg_restore` з адресою нового сервера.
5. Перевірте таблиці, кількість рядків, обмеження, індекси та права доступу.
6. Лише після успішної перевірки погодьте перемикання застосунку на новий сервер.

Приклад команди резервування з віддаленого сервера:

```bash
pg_dump -h OLD_HOST -p 5432 -U migration_user -d practice_23 -F c -f practice_23_backup.dump
```

Приклад відновлення на новому сервері:

```bash
pg_restore -h NEW_HOST -p 5432 -U migration_user -d practice_23_new -v practice_23_backup.dump
```

Замініть `OLD_HOST`, `NEW_HOST` і назви баз на фактичні значення. Не відкривайте PostgreSQL усьому Інтернету заради міграції; використовуйте VPN або захищений канал.

## 7. Контроль після відновлення

```sql
SELECT current_database(), current_user, version();
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public' AND table_type = 'BASE TABLE'
ORDER BY table_name;
SELECT COUNT(*) AS units_count FROM public.units;
SELECT COUNT(*) AS personnel_count FROM public.personnel;
SELECT COUNT(*) AS equipment_count FROM public.equipment;
```

Порівняйте результати з вихідною БД. Додатково перевірте зовнішні ключі та права ролей.

## Висновок

Резервна копія має сенс лише тоді, коли її можна відновити. Регулярно створюйте копії, зберігайте їх окремо від сервера, обмежуйте доступ, контролюйте успішність завдань і періодично проводьте тестове відновлення.
