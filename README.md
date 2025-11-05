## Hello 👏 — here’s your `README.md`

It explains:
* ✅ your entire base content
* ✅ new `setup.sh` behavior
* ✅ port conflict prompts (with `HOST:CONTAINER` explanation)
* ✅ destination path option
* ✅ updated instructions for API & Web templates

---

# 🐳 Rails Docker Boilerplates

> Modular **Rails + Docker** setup templates — ready for **API-only** and **Full Web** apps, with **PostgreSQL**, **MySQL**, or **SQLite**.

---

## 🚀 Overview

This repository provides **ready-to-use Docker-first setups** for quickly bootstrapping new Ruby on Rails applications.

Each template is **self-contained** and **configurable**, so you can spin up new Rails projects in minutes — no system Ruby, Bundler, or DB installation required.

---

## 📁 Folder Structure

```
rails-docker-boilerplates/
├── setup.sh                     # Guided script to choose and copy a template
├── templates/
│   ├── api-postgres/            # Rails API + PostgreSQL
│   ├── api-mysql/               # Rails API + MySQL
│   ├── web-postgres/            # Full Rails app + PostgreSQL
│   └── web-sqlite/              # Full Rails app + SQLite
└── README.md                    # This file
```

---

## ⚙️ Prerequisites

* [Docker](https://docs.docker.com/get-docker/)
* [Docker Compose](https://docs.docker.com/compose/)
* [Git](https://git-scm.com/)

---

## 🧩 Choose and Create a New Project

```bash
git clone https://github.com/yourname/rails-docker-boilerplates.git
cd rails-docker-boilerplates

# Run setup wizard
bash setup.sh
```

You’ll be guided through:

1. Selecting a Rails setup (API/Web + DB type)
2. Choosing a destination folder
3. Handling database port conflicts
4. Optionally building your Docker image

---

## ⚙️ Port Conflict Detection (New Feature)

If the default DB port (e.g. **5454** for Postgres or **3307** for MySQL) is already in use,
the script will **prompt you** like this:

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

It will automatically update your `docker-compose.yml` accordingly:

```yaml
ports:
  - "3310:3306"  # HOST:CONTAINER
```

---

## 🧰 Initialize and Run

```bash
cd new-app

# Build the image
docker compose build

# Generate Rails project
# (for API setups)
docker compose run --rm api rails new . --force --api --database=postgresql

# (for Web setups)
docker compose run --rm web rails new . --force --database=postgresql

# Create the database
docker compose run --rm api rails db:create   # or 'web' for full app

# Start the app
docker compose up
```

### Visit:

* API apps → [http://localhost:3001](http://localhost:3001)
* Web apps → [http://localhost:3000](http://localhost:3000)

---

## 🔍 Key Differences Between Templates

| Template       | Rails Mode | DB         | DB Container | Port | Gems                             | Typical Use                 |
| -------------- | ---------- | ---------- | ------------ | ---- | -------------------------------- | --------------------------- |
| `api-postgres` | API-only   | PostgreSQL | ✅ Yes        | 3001 | `pg`                             | JSON APIs, backend services |
| `api-mysql`    | API-only   | MySQL      | ✅ Yes        | 3001 | `mysql2`                         | MySQL-based APIs            |
| `web-postgres` | Full Rails | PostgreSQL | ✅ Yes        | 3000 | `pg`, `webpacker`, `turbo-rails` | Web + API hybrid apps       |
| `web-sqlite`   | Full Rails | SQLite     | ❌ No         | 3000 | `sqlite3`, `webpacker`           | Local or lightweight apps   |

---

## 🧠 What’s New

| Feature                      | Description                                                                                  |
| ---------------------------- | -------------------------------------------------------------------------------------------- |
| 🗂️ **Destination Path**     | Choose where your new Rails project should be created (e.g., `~/Projects`).                  |
| 🔢 **DB Port Detection**     | Checks if default DB port (5454/3307) is taken, and asks you to pick or auto-select another. |
| 🪄 **Automatic Port Update** | Updates your `docker-compose.yml` with the chosen or detected port.                          |
| 💬 **Cleaner Prompts**       | Script provides guided, human-readable CLI messages.                                         |
| 🧱 **Cross-Platform**        | Works on Linux, macOS, and Windows (WSL).                                                    |

---

## 💎 Common Docker Commands

### ▶️ Start app normally

```bash
docker compose up
```

### 🧱 Build or rebuild images

```bash
docker compose build
```

### 🐚 Enter Rails container bash shell

For API setups:

```bash
docker compose exec api bash
```

For Web setups:

```bash
docker compose exec web bash
```

Now you can run commands like:

```bash
rails c               # Rails console
rails db:migrate      # Run migrations
rails g model Post title:string
```

---

## 🧩 Adding New Gems

1. Open the `Gemfile` in your project and add your gem:

   ```ruby
   gem "rack-cors"
   gem "devise"
   ```
2. Save the file.
3. Run inside container:

   ```bash
   docker compose exec api bundle install
   # or
   docker compose exec web bundle install
   ```
4. Rebuild the container:

   ```bash
   docker compose down
   docker compose up --build
   ```

💡 *Rebuilding ensures new gems are baked into the Docker image.*

---

## 🧰 Fixing Common Permission / PID Issues

If you see:

```
A server is already running. Check /usr/src/app/tmp/pids/server.pid
```

✅ Fix it by removing the file inside the container:

```bash
docker compose exec api rm -f tmp/pids/server.pid
# or
docker compose exec web rm -f tmp/pids/server.pid
```

You can also reset permissions:

```bash
docker compose exec api chmod -R 777 tmp
```

---

## 🧹 Clean Up

Stop containers:

```bash
docker compose down
```

Remove volumes (for a fresh DB):

```bash
docker compose down -v
```

---

## 🧠 Notes & Tips

* To add extra packages (e.g., Node, ImageMagick), edit the `Dockerfile` and rebuild.
* To persist SQLite data, mount your local `db/` folder:

  ```yaml
  volumes:
    - ./db:/usr/src/app/db
  ```
* For production, integrate NGINX or Passenger using the sample `.conf` files under `config/`.

---

## ✅ Summary

| Benefit             | Description                          |
| ------------------- | ------------------------------------ |
| 🚀 **Fast setup**   | Start any Rails + DB combo instantly |
| 🧱 **Consistency**  | Uniform structure across all apps    |
| 🐳 **Docker-first** | No host Ruby or DB dependencies      |
| 🧩 **Extensible**   | Add new templates easily             |
| 🔁 **Reproducible** | Identical results on any machine     |

---

## 🧑‍💻 Example Workflow

```bash
# Clone repo
git clone https://github.com/yourname/rails-docker-boilerplates.git

# Launch setup wizard
bash setup.sh

# Choose destination, DB type, and confirm port
# e.g., create ~/Projects/my_api_app

# Build and run
cd ~/Projects/my_api_app
docker compose build
docker compose run --rm api rails new . --force --api --database=postgresql
docker compose run --rm api rails db:create
docker compose up
```

✅ Done! Your Rails app is live inside Docker — isolated, consistent, and production-ready.

---
