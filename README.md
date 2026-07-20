# PostgreSQL Environment & Migrations

Набор Make-команд для управления локальным окружением PostgreSQL и SQL-миграциями через `golang-migrate` в Docker.

## Требования

Перед началом работы убедитесь, что установлены:

- Docker
- Docker Compose
- GNU Make

## Подготовка

Создайте файл `.env` в корне проекта.

Пример:

```env
POSTGRES_USER=postgres
POSTGRES_PASSWORD=postgres
POSTGRES_DB=todo
```

> Все команды автоматически используют значения из `.env`.

---

# Запуск окружения

## Запустить PostgreSQL

```bash
make env-up
```

После запуска контейнер PostgreSQL будет готов к работе.

---

## Остановить PostgreSQL

```bash
make env-down
```

---

## Полностью удалить данные PostgreSQL

⚠️ **Внимание!**

Команда удаляет локальный volume (`out/pgdata`) со всеми данными базы.

```bash
make env-cleanup
```

Перед удалением будет запрошено подтверждение.

---

# Работа с миграциями

Все миграции находятся в каталоге:

```
migrations/
```

Для выполнения миграций используется контейнер `todo-postgres-migration`.

---

## Создать новую миграцию

```bash
make migrate-create seq=create_users_table
```

Будут созданы файлы вида:

```
000001_create_users_table.up.sql
000001_create_users_table.down.sql
```

---

## Применить все миграции

```bash
make migrate-up
```

---

## Откатить последнюю миграцию

```bash
make migrate-down
```

---

## Сбросить dirty-флаг миграций

Если миграции завершились с ошибкой и база находится в состоянии `dirty`, выполните:

```bash
make migrate-force version=0
```

или укажите нужную версию:

```bash
make migrate-force version=5
```

---

# Проброс портов PostgreSQL

Если необходимо подключиться к PostgreSQL с хоста (например, через DBeaver, DataGrip или psql), можно включить отдельный контейнер с пробросом портов.

## Включить проброс

```bash
make env-port-forward
```

---

## Выключить проброс

```bash
make env-port-close
```

---

# Полезные команды

| Команда | Описание |
|---------|----------|
| `make env-up` | Запустить PostgreSQL |
| `make env-down` | Остановить PostgreSQL |
| `make env-cleanup` | Удалить контейнер и данные PostgreSQL |
| `make migrate-create seq=name` | Создать новую миграцию |
| `make migrate-up` | Применить все миграции |
| `make migrate-down` | Откатить последнюю миграцию |
| `make migrate-force version=N` | Сбросить dirty-флаг миграций |
| `make env-port-forward` | Открыть доступ к PostgreSQL с хоста |
| `make env-port-close` | Закрыть доступ к PostgreSQL |

---

# Структура проекта

```
.
├── .env
├── Makefile
├── docker-compose.yml
├── migrations/
│   ├── 000001_init.up.sql
│   └── 000001_init.down.sql
└── out/
    └── pgdata/
```

---

# Используемые технологии

- Docker
- Docker Compose
- PostgreSQL
- golang-migrate
- GNU Make
