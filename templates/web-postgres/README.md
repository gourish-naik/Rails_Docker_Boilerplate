# Rails Web App with PostgreSQL (Docker Setup)

## 🧰 Prerequisites
- Docker
- Docker Compose

---

## ⚙️ Setup Steps

### 1. Build Docker image
```bash
docker compose build

2. Create Rails app inside Docker
docker compose run --rm web rails new . --force --database=postgresql

3. Setup database
docker compose run --rm web rails db:create
docker compose run --rm web rails db:migrate

4. Start the application
docker compose up


The app will be available at:
👉 http://localhost:3000


---

### 9️⃣ **config/rails_web.conf** (Optional)
**Path:** `templates/web-postgres/config/rails_web.conf`

```nginx
server {
    listen 80;
    server_name localhost;

    root /home/app/rails_web_app/public;

    passenger_enabled on;
    passenger_user app;
    passenger_app_env development;
}

✅ After Template is Ready

When you want to create a new Rails web app, just:

# Go into template folder
cd templates/web-postgres

# Build Docker image
docker compose build

# Generate Rails app inside Docker
docker compose run --rm web rails new . --force --database=postgresql

# Create DB
docker compose run --rm web rails db:create

# Start app
docker compose up


Then open →
🌐 http://localhost:3000
