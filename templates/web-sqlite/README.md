# Rails Web App with SQLite (Docker Setup)

A minimal Rails setup using SQLite — no database container required.  
Perfect for small apps, local prototyping, or demos.

---

## 🧰 Prerequisites
- Docker
- Docker Compose

---

## ⚙️ Setup Steps

### 1. Build Docker image
```bash
docker compose build

2. Generate Rails web project
docker compose run --rm web rails new . --force --database=sqlite3

3. Setup database
docker compose run --rm web rails db:create
docker compose run --rm web rails db:migrate

4. Start the server
docker compose up


Visit your app at
👉 http://localhost:3000


---

### 7️⃣ **config/rails_web_sqlite.conf (Optional)**
**Path:** `templates/web-sqlite/config/rails_web_sqlite.conf`

```nginx
server {
    listen 80;
    server_name localhost;

    root /home/app/rails_web_sqlite/public;

    passenger_enabled on;
    passenger_user app;
    passenger_app_env development;
}

✅ After Setup

Run the following:

cd templates/web-sqlite

# Build Docker image
docker compose build

# Generate new Rails web app
docker compose run --rm web rails new . --force --database=sqlite3

# Create database
docker compose run --rm web rails db:create

# Start the app
docker compose up


Then visit:
🌐 http://localhost:3000