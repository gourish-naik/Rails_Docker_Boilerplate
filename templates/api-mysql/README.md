# Rails API with MySQL (Docker Setup)

## 🧰 Prerequisites
- Docker
- Docker Compose

---

## ⚙️ Setup Steps

### 1. Build Docker image
```bash
docker compose build

2. Generate Rails API project inside container
docker compose run --rm api rails new . --force --api --database=mysql

3. Create and migrate database
docker compose run --rm api rails db:create
docker compose run --rm api rails db:migrate

4. Start application
docker compose up


Your Rails API is live at:
👉 http://localhost:3001


---

### 9️⃣ **config/rails_api_mysql.conf** *(Optional)*
**Path:** `templates/api-mysql/config/rails_api_mysql.conf`

```nginx
server {
    listen 80;
    server_name localhost;

    root /home/app/rails_api_mysql/public;

    passenger_enabled on;
    passenger_user app;
    passenger_app_env development;
}

✅ After Setup

When you want to create a new Rails API app with MySQL:

cd templates/api-mysql

# Build image
docker compose build

# Create new Rails API project
docker compose run --rm api rails new . --force --api --database=mysql

# Create DB
docker compose run --rm api rails db:create

# Start
docker compose up


Then visit:
🌐 http://localhost:3001