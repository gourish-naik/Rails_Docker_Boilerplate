#!/bin/bash
# ===========================================================
# Rails Docker Boilerplate Setup Script (Interactive Port Version)
# ===========================================================
# Features:
#  - Choose template (API/Web + Postgres/MySQL/SQLite)
#  - Choose destination path with proper validation
#  - Detect and prompt if DB port already in use
# ===========================================================

print_header() {
  echo ""
  echo "🐳===================================================="
  echo "     Rails Docker Boilerplates - Setup Wizard"
  echo "====================================================🐳"
  echo ""
}

choose_template() {
  echo "Choose your Rails setup template:"
  echo "--------------------------------"
  echo "1) API - PostgreSQL"
  echo "2) API - MySQL"
  echo "3) Web - PostgreSQL"
  echo "4) Web - SQLite"
  echo ""
  read -p "Enter your choice (1-4): " choice
}

get_template_path() {
  case $choice in
    1) TEMPLATE_PATH="templates/api-postgres"; DEFAULT_PORT=5454; SERVICE="api"; DB_TYPE="postgresql" ;;
    2) TEMPLATE_PATH="templates/api-mysql"; DEFAULT_PORT=3307; SERVICE="api"; DB_TYPE="mysql" ;;
    3) TEMPLATE_PATH="templates/web-postgres"; DEFAULT_PORT=5454; SERVICE="web"; DB_TYPE="postgresql" ;;
    4) TEMPLATE_PATH="templates/web-sqlite"; SERVICE="web"; DB_TYPE="sqlite3" ;;
    *) echo "❌ Invalid choice. Exiting."; exit 1 ;;
  esac
}

validate_and_resolve_path() {
  local input_path="$1"
  local resolved_path=""
  
  # Handle empty input (current directory)
  if [ -z "$input_path" ]; then
    echo "$(pwd)"
    return 0
  fi
  
  # Expand tilde to home directory
  input_path="${input_path/#\~/$HOME}"
  
  # Convert to absolute path
  if [[ "$input_path" = /* ]]; then
    # Already absolute path
    resolved_path="$input_path"
  else
    # Relative path - resolve from current directory
    resolved_path="$(pwd)/$input_path"
  fi
  
  # Normalize path (remove .., ., and duplicate slashes)
  resolved_path=$(echo "$resolved_path" | sed 's#//*#/#g')
  
  echo "$resolved_path"
  return 0
}

ask_destination_path() {
  echo ""
  read -p "Enter destination path (default: current directory): " DEST_PATH_INPUT

  # If empty, use current working directory
  if [ -z "$DEST_PATH_INPUT" ]; then
    DEST_PATH=$(pwd)
  else
    # Auto-fix missing leading slash for absolute paths
    if [[ "$DEST_PATH_INPUT" != /* && "$DEST_PATH_INPUT" != "~"* ]]; then
      # User typed something like home/gourish/learn — fix it
      echo "⚠️  You entered a relative-looking path. Converting to absolute (/home/gourish/learn)..."
      DEST_PATH_INPUT="/$DEST_PATH_INPUT"
    fi

    # Expand ~ and relative paths safely, resolve full path
    DEST_PATH=$(eval echo "$DEST_PATH_INPUT")

    # Resolve to canonical absolute path if possible
    if command -v realpath >/dev/null 2>&1; then
      DEST_PATH=$(realpath -m "$DEST_PATH")
    fi
  fi

  # Create directory if missing
  if [ ! -d "$DEST_PATH" ]; then
    echo "📂 Destination path doesn’t exist. Creating: $DEST_PATH"
    mkdir -p "$DEST_PATH" 2>/dev/null
    if [ $? -ne 0 ]; then
      echo "❌ Error: Unable to create destination path. Check permissions."
      exit 1
    fi
  fi

  # Verify write permission
  if [ ! -w "$DEST_PATH" ]; then
    echo "❌ Error: You don’t have write permissions for $DEST_PATH"
    exit 1
  fi

  echo "✅ Destination path verified: $DEST_PATH"
}


create_new_app() {
  echo ""
  read -p "Enter your new Rails app name (e.g. my_api_service): " APP_NAME

  # Validate that APP_NAME is not empty
  if [ -z "$APP_NAME" ]; then
    echo "❌ Error: App name cannot be empty."
    exit 1
  fi
  
  # Remove any path separators from app name
  APP_NAME=$(echo "$APP_NAME" | tr -d '/')

  APP_PATH="$DEST_PATH/$APP_NAME"

  # Check if folder already exists
  if [ -d "$APP_PATH" ]; then
    echo "⚠️  Folder '$APP_PATH' already exists!"
    read -p "Do you want to overwrite it? (y/n): " overwrite
    if [ "$overwrite" != "y" ]; then
      echo "🚫 Aborting setup."
      exit 1
    fi
    rm -rf "$APP_PATH"
  fi

  # Copy template
  echo "📦 Creating app folder: $APP_PATH"
  mkdir -p "$APP_PATH"
  cp -r "$TEMPLATE_PATH/." "$APP_PATH"
  if [ $? -ne 0 ]; then
    echo "❌ Error: Failed to copy template files."
    exit 1
  fi

  echo "✅ App template copied successfully!"
}

port_in_use() {
  lsof -i:$1 &>/dev/null
  return $?
}

handle_port_conflict() {
  if [[ "$choice" =~ ^(1|2|3)$ ]]; then
    local port=$DEFAULT_PORT

    if port_in_use "$port"; then
      echo ""
      echo "⚠️  Port $port is already in use."
      echo ""
      echo "📘 Info:"
      echo "  → In 'ports: \"HOST:CONTAINER\"',"
      echo "    HOST is your local machine port (e.g., 3307)"
      echo "    CONTAINER is inside Docker (e.g., 3306 or 5432)"
      echo ""
      echo "Choose what to do:"
      echo "1) Enter a new port manually"
      echo "2) Auto-select a free port"
      echo ""
      read -p "Enter your choice (1/2): " port_choice

      if [ "$port_choice" == "1" ]; then
        read -p "Enter new host port (e.g. 5456): " new_port
        port=$new_port
      else
        while port_in_use "$port"; do
          port=$((port+1))
        done
        echo "🔍 Auto-selected free port: $port"
      fi
    fi

    # Replace in docker-compose.yml
    sed -i.bak "s/[0-9]*:5432/${port}:5432/g" "$APP_PATH/docker-compose.yml"
    sed -i.bak "s/[0-9]*:3306/${port}:3306/g" "$APP_PATH/docker-compose.yml"
    rm -f "$APP_PATH/docker-compose.yml.bak"

    echo ""
    echo "✅ Updated docker-compose.yml with host port: $port"
  fi
}

# ------------------------------
# Function: post_setup_actions
# ------------------------------
post_setup_actions() {
  GREEN="\033[1;32m"
  YELLOW="\033[1;33m"
  BLUE="\033[1;34m"
  CYAN="\033[1;36m"
  RED="\033[1;31m"
  BOLD="\033[1m"
  RESET="\033[0m"

  echo ""
  echo -e "${GREEN}✅ Template successfully copied to:${RESET} ${CYAN}$APP_PATH${RESET}"
  echo ""

  read -p "$(echo -e "${YELLOW}🔧 Do you want to build Docker images now? (y/n): ${RESET}")" build_now
  echo ""

  if [ "$build_now" == "y" ]; then
    cd "$APP_PATH"
    echo -e "${BLUE}📦 Building Docker image...${RESET}"
    docker compose build
    echo ""
    echo -e "${GREEN}✅ Build complete!${RESET}"
  else
    echo -e "${YELLOW}⚠️  Skipping Docker build. You can build it later with:${RESET} ${CYAN}docker compose build${RESET}"
  fi

  echo ""
  echo -e "${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
  echo -e "${BOLD}${CYAN}🎯 Next Steps — Your Project Is Ready!${RESET}"
  echo -e "${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
  echo ""

  echo -e "${BOLD}1️⃣   Navigate into your new app:${RESET}"
  echo -e "   ${CYAN}cd $APP_PATH${RESET}"
  echo ""

  if [ "$DB_TYPE" == "sqlite3" ]; then
    echo -e "${BOLD}2️⃣   Generate your Rails app (SQLite):${RESET}"
    echo -e "   ${CYAN}docker compose run --rm $SERVICE rails new . --force --database=sqlite3${RESET}"
  elif [ "$SERVICE" == "api" ]; then
    echo -e "${BOLD}2️⃣   Generate your Rails API project:${RESET}"
    echo -e "   ${CYAN}docker compose run --rm $SERVICE rails new . --force --api --database=$DB_TYPE${RESET}"
  else
    echo -e "${BOLD}2️⃣   Generate your Rails Web project:${RESET}"
    echo -e "   ${CYAN}docker compose run --rm $SERVICE rails new . --force --database=$DB_TYPE${RESET}"
  fi
  echo ""

  echo -e "${BOLD}3️⃣   Create and migrate the database:${RESET}"
  echo -e "   ${CYAN}docker compose run --rm $SERVICE rails db:create${RESET}"
  echo -e "   ${CYAN}docker compose run --rm $SERVICE rails db:migrate${RESET}"
  echo -e "${BOLD}          ━━━━ OR ━━━      ${RESET}"
  echo -e "${CYAN}💡 Running docker up is an alternative:${RESET}"
  echo -e "   ${CYAN}docker compose up${RESET}"
  echo ""

  echo -e "${BOLD}4️⃣ Start your Rails app:${RESET}"
  echo -e "   ${CYAN}docker compose up${RESET}"
  echo ""

  echo -e "${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
  echo -e "${GREEN}💡 Note:${RESET}"
  echo -e "   If you ever get a port error:"
  echo -e "   ${YELLOW}HOST:CONTAINER${RESET} → left is your machine, right is inside Docker."
  echo -e "   Example:${CYAN}"
  echo '     ports:
       - "3307:3306"'
  echo -e "${RESET}   Update HOST port if it's already taken."
  echo -e "${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
  echo ""

  if [ "$SERVICE" == "api" ]; then
    echo -e "${BOLD}🌐 Your API will run at:${RESET} ${CYAN}http://localhost:3001${RESET}"
  else
    echo -e "${BOLD}🌐 Your web app will run at:${RESET} ${CYAN}http://localhost:3000${RESET}"
  fi
  echo ""
  echo -e "${GREEN}🚀 Setup complete! Enjoy coding 🎉${RESET}"
  echo ""
}


# -----------------------------------------------------------
# Main script execution
# -----------------------------------------------------------
print_header
choose_template
get_template_path
ask_destination_path
create_new_app
handle_port_conflict
post_setup_actions
