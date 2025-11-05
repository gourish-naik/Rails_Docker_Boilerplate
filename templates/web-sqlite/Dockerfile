FROM ruby:3.2.2
WORKDIR /usr/src/app

# Install system dependencies for Rails + SQLite
RUN apt-get update -qq && apt-get install -y build-essential nodejs yarn sqlite3 libsqlite3-dev

# Install Bundler
RUN gem install bundler

# Copy Gem configuration first
COPY Gemfile Gemfile.lock ./

# Install Ruby gems
RUN bundle install

# Copy application files
COPY . .

# Expose Rails default port
EXPOSE 3000

# Run Rails server
CMD ["bash", "-c", "rm -f tmp/pids/server.pid && bundle exec rails s -p 3000 -b '0.0.0.0'"]


# ✅ Note: No external DB image or .env files are needed — SQLite stores data in local .sqlite3 files inside the container or mounted volume.