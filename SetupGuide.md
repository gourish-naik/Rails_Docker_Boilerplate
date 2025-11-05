## Hello 👏 — here’s your `Setup Guide`

# 🪄 Usage

 A step-by-step testing guide designed for **you or any contributor** to verify that the entire `rails-docker-boilerplates` repo (and each template) works correctly.

It’s written like an internal QA + usage checklist — clean, concise, and GitHub-friendly.

---

# 🧪 Rails Docker Boilerplates — Setup & Testing Guide

> Use this document to verify that your boilerplate and setup script (`setup.sh`) work end-to-end across all template types.

---

## ✅ Purpose

This guide helps you **test and validate**:

1. The `setup.sh` script’s interactive flow
2. Template file copying and port handling
3. Rails project generation inside Docker
4. Database connectivity & successful app startup

---

## ⚙️ Prerequisites

Ensure your system has:

* 🐳 **Docker** ≥ 20.x
* ⚙️ **Docker Compose** ≥ 2.x
* 💻 **Git** ≥ 2.20
* 🧱 Optional: **lsof** command (used to check port availability)

---

## 📁 1. Project Structure Verification

Before testing, confirm your repo layout:

```
rails-docker-boilerplates/
├── setup.sh
├── templates/
│   ├── api-postgres/
│   ├── api-mysql/
│   ├── web-postgres/
│   └── web-sqlite/
└── README.md
```

If this structure differs, fix it before proceeding.

---

## 🧩 2. Run the Setup Wizard

```bash
cd rails-docker-boilerplates
chmod +x setup.sh
./setup.sh
```

### Expected Behavior:

* CLI asks for template type (API/Web + DB type)
* CLI asks where to create the new app (destination path)
* If the default DB port (e.g., 5454 or 3307) is **already in use**,
  you’ll see this prompt:

```
⚠️ Port 3307 is already in use.

📘 Info:
  → In 'ports: "HOST:CONTAINER"',
    HOST is your local machine port (e.g., 3307)
    CONTAINER is inside Docker (e.g., 3306 for MySQL)

Choose what to do:
1) Enter a new port manually
2) Auto-select a free port
```

* After confirmation, your new project folder (e.g. `my_test_api`) should appear in your chosen destination path.

---

## 🧱 3. Inspect the Generated Project

Check that the following files exist in your new project:

```
my_test_api/
├── Dockerfile
├── docker-compose.yml
├── .env.*
├── database.yml
├── Gemfile
└── README.md
```

Also confirm:

* `docker-compose.yml` ports are updated correctly (e.g. `5456:5432`)
* `.env.docker` has your DB credentials
* `Dockerfile` matches the expected Ruby + system deps

---

## 🧰 4. Build the Docker Environment

```bash
cd my_test_api
docker compose build
```

### Expected Outcome:

* Docker pulls the correct base image (`ruby:3.2.2`, `postgres:15`, etc.)
* `bundle install` runs successfully
* No permission or missing-file errors

---

## 🧱 5. Generate the Rails Application

Depending on your setup type:

**API (PostgreSQL):**

```bash
docker compose run --rm api rails new . --force --api --database=postgresql
```

**API (MySQL):**

```bash
docker compose run --rm api rails new . --force --api --database=mysql
```

**Web (PostgreSQL):**

```bash
docker compose run --rm web rails new . --force --database=postgresql
```

**Web (SQLite):**

```bash
docker compose run --rm web rails new . --force --database=sqlite3
```

### Expected Outcome:

* Rails scaffolding files appear in your directory.
* `Gemfile.lock` gets populated.
* No “command not found” errors.

---

## 🗃️ 6. Create and Migrate the Database

```bash
docker compose run --rm api rails db:create
docker compose run --rm api rails db:migrate
# or use 'web' if you’re testing web templates
```

### Expected Outcome:

* Database created successfully (no connection errors)
* Logs show:

  ```
  Created database 'rails_json_api'
  ```
* Migrations run cleanly.

---

## 🚀 7. Run the Application

```bash
docker compose up
```

### Expected Behavior:

* Rails boots with no crash.

* Console shows something like:

  ```
  => Booting Puma
  => Rails 7.x.x application starting
  Listening on 0.0.0.0:3001
  ```

* Visit:

  * API templates → [http://localhost:3001/up](http://localhost:3001/up)
  * Web templates → [http://localhost:3000/rails/info/routes](http://localhost:3000/rails/info/routes)

✅ You should see a JSON or Rails info response.

---

## 🧩 8. Container Debugging (Optional)

To inspect or troubleshoot:

```bash
docker compose exec api bash
# or
docker compose exec web bash
```

### Inside Bash, test:

```bash
rails c
rails db:migrate:status
```

---

## 🧰 9. Permission & PID Checks

If you get:

```
A server is already running. Check /usr/src/app/tmp/pids/server.pid
```

Fix it by:

```bash
docker compose exec api rm -f tmp/pids/server.pid
docker compose exec api chmod -R 777 tmp
```

---

## 🧹 10. Cleanup and Retest

Stop everything:

```bash
docker compose down
```

To completely reset:

```bash
docker compose down -v
```

Then re-run the setup with a different template type to confirm the script works for all four combinations.

---

## 🧠 Test Matrix

| Template         | Command Example                                                               | Expected Port | DB Type  | DB Container | Works? |
| ---------------- | ----------------------------------------------------------------------------- | ------------- | -------- | ------------ | ------ |
| API - PostgreSQL | `docker compose run --rm api rails new . --force --api --database=postgresql` | 5454+         | Postgres | ✅            | ☐      |
| API - MySQL      | `docker compose run --rm api rails new . --force --api --database=mysql`      | 3307+         | MySQL    | ✅            | ☐      |
| Web - PostgreSQL | `docker compose run --rm web rails new . --force --database=postgresql`       | 5454+         | Postgres | ✅            | ☐      |
| Web - SQLite     | `docker compose run --rm web rails new . --force --database=sqlite3`          | —             | SQLite   | ❌            | ☐      |

(✅ = Confirmed OK, ☐ = To be tested)

---

## 📦 11. Expected Results Summary

| Step                                 | Result |
| ------------------------------------ | ------ |
| `setup.sh` runs without errors       | ✅      |
| Template copied to destination       | ✅      |
| Port conflict handled gracefully     | ✅      |
| Docker build successful              | ✅      |
| Rails app generated inside container | ✅      |
| Database created and migrated        | ✅      |
| App runs on localhost:3000/3001      | ✅      |
| No PID or permission errors          | ✅      |

---

## 🧭 12. Bonus: Test Multi-App Port Isolation

Run two apps simultaneously (one PostgreSQL, one MySQL)
to confirm ports auto-increment and don’t conflict.

Expected:

```
API-Postgres uses 5454
API-MySQL auto-assigned 3308
```

Both containers start cleanly. 🎉

---

## ✅ Final Notes

* Every time you re-test, use a **fresh app name** (e.g., `my_api_test2`)
* Keep the setup script executable: `chmod +x setup.sh`
* If you edit templates, rebuild: `docker compose build --no-cache`

---

**Author:** Gourish
**Purpose:** Internal test checklist for `rails-docker-boilerplates`
**Version:** 1.0.0
**Last Updated:** *$(date +%Y-%m-%d)*

---
