**`port_management_commands`** 

---

# 🧭 Port & Docker Management Commands

> Handy reference for checking, freeing, and managing ports
> used by Rails + Docker projects.
> Works on Linux, macOS, and WSL.

---

## 🧠 General Network & Port Inspection

### 🔍 List all open listening ports

```bash
# Shows all processes currently listening on TCP/UDP ports.
sudo lsof -i -P -n | grep LISTEN
```

### 🔍 Find which process uses a specific port

```bash
# Replace 5454 with the port you want to check.
sudo lsof -i :5454
```

### 🔍 Show all network listeners (alternative)

```bash
# Uses ss (modern replacement for netstat)
sudo ss -tulwn
```

### 🔍 Check specific port using netstat

```bash
# Also shows which program owns it.
sudo netstat -tulnp | grep LISTEN
```

---

## 🧰 Process Management

### 🔪 Kill process by PID

```bash
# Replace 44789 with the PID from lsof output.
sudo kill -9 44789
```

### 🧹 Kill whatever is using a given port

```bash
# Forcefully kills any process using the given port.
sudo kill -9 $(sudo lsof -t -i :5454)
```

---

## 🐳 Docker Commands

### 🧾 List all running containers

```bash
docker ps
```

### 🧾 Show all containers (including stopped)

```bash
docker ps -a
```

### 🔍 Find containers exposing a specific port

```bash
docker ps | grep 5454
```

### ⛔ Stop a specific container

```bash
# Replace <container_id> with the ID from docker ps
docker stop <container_id>
```

### 🧼 Remove a stopped container

```bash
docker rm <container_id>
```

### 🧹 Stop all running containers

```bash
docker stop $(docker ps -q)
```

### 🧹 Remove all containers (running or stopped)

```bash
docker rm -f $(docker ps -aq)
```

### 🧹 Remove all unused Docker data

```bash
# Cleans up stopped containers, dangling images, and volumes
docker system prune -a --volumes -f
```

### 🧭 List Docker container port mappings

```bash
# Shows which container maps which host ports
docker ps --format "table {{.ID}}\t{{.Image}}\t{{.Ports}}"
```

---

## 🌐 Docker Networks

### 🧾 List Docker networks

```bash
docker network ls
```

### 🧩 Inspect a specific network

```bash
docker network inspect <network_name>
```

### 🧹 Remove unused networks

```bash
docker network prune -f
```

---

## 📦 Docker Compose Shortcuts

### 🏗️ Build or rebuild images

```bash
docker compose build
```

### ▶️ Start containers in foreground

```bash
docker compose up
```

### 💤 Start in detached mode

```bash
docker compose up -d
```

### ⛔ Stop containers

```bash
docker compose down
```

### 🧹 Stop and remove volumes

```bash
docker compose down -v
```

### 🔄 Rebuild and restart fresh

```bash
docker compose down -v && docker compose up --build
```

---

## 🧩 Combined One-Liners

### 🚀 Free a specific port used by Docker

```bash
# Automatically stops the container using that port.
docker stop $(docker ps -q --filter "publish=5455") 2>/dev/null
```

### 🧹 Stop all containers and prune everything

```bash
docker stop $(docker ps -q) && docker system prune -a --volumes -f
```

### 🕵️ Show containers using ports 3000–3005

```bash
docker ps | egrep "3000|3001|3002|3003|3004|3005"
```

---

## 🧑‍🔧 Debugging Rails & Docker

### 🐚 Enter Rails container shell

```bash
docker compose exec api bash
# or
docker compose exec web bash
```

### 🧱 Fix Rails server.pid lock

```bash
docker compose exec api rm -f tmp/pids/server.pid
```

### 🔧 Reset tmp folder permissions

```bash
docker compose exec api chmod -R 777 tmp
```

---

## 🧹 Full Cleanup & Verification Workflow

```bash
# 1. Check if port 5454 is used
sudo lsof -i :5454

# 2. Find and stop any container using it
docker ps | grep 5454
docker stop $(docker ps -q --filter "publish=5454")

# 3. Verify port is free
sudo lsof -i :5454

# 4. Clean up any old volumes/networks
docker system prune -a --volumes -f
docker network prune -f
```

---

## 🧠 Common Ports Reference

| Service       | Typical Port | Description               |
| ------------- | ------------ | ------------------------- |
| Rails Web App | 3000         | Default web server port   |
| Rails API     | 3001         | Alternate API server port |
| PostgreSQL    | 5432 / 5454  | DB service                |
| MySQL         | 3306 / 3307  | DB service                |
| Redis         | 6379         | Caching or Sidekiq        |
| Nginx / HTTP  | 80           | Web proxy                 |
| HTTPS         | 443          | Secure web proxy          |

---

## 💡 Pro Tip

You can make an alias to quickly free ports:

```bash
alias freeport='sudo kill -9 $(sudo lsof -t -i :)'
```

Usage:

```bash
freeport 5454
```

---

## 🧩 Bonus: Interactive Port Cleaner Script

To quickly list and stop processes:

```bash
sudo lsof -i -P -n | grep LISTEN
read -p "Enter port to kill: " port
sudo kill -9 $(sudo lsof -t -i :$port)
echo "✅ Port $port has been freed!"
```

---

**File name:** `port_management_commands.md`
**Author:** Gourish
**Purpose:** Quick reference for Docker, Rails, and port management
**Last updated:** `$(date +%Y-%m-%d)`

---
