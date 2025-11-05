# Rails API with PostgreSQL (Docker Setup)

## 🧰 Prerequisites
- Docker
- Docker Compose

---

## ⚙️ Setup Steps

### 1. Build Docker image
```bash
docker compose build

2. Create Rails API inside container
docker compose run --rm api rails new . --force --api --database=postgresql

3. Create and migrate the database
docker compose run --rm api rails db:create
docker compose run --rm api rails db:migrate

4. Start the app
docker compose up


Your API will be available at:
👉 http://localhost:3001


---

### 9️⃣ **config/rails_json_api.conf (Optional)**
**Path:** `templates/api-postgres/config/rails_json_api.conf`

This is optional (for nginx/passenger environments):

```nginx
server {
    listen 80;
    server_name localhost;

    root /home/app/rails_json_api/public;

    passenger_enabled on;
    passenger_user app;

    passenger_app_env development;
}

✅ After Template is Ready

Once all files are added, you can use it as a base:

# From your main repo
cd templates/api-postgres

# Build image
docker compose build

# Create a new Rails API (inside Docker)
docker compose run --rm api rails new . --force --api --database=postgresql

# Create database
docker compose run --rm api rails db:create

# Start everything
docker compose up


Your app will be live at
👉 http://localhost:3001