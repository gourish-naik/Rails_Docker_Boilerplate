FROM ruby:3.2.2
WORKDIR /usr/src/app

# Install system-level dependencies
RUN apt-get update -qq && apt-get install -y build-essential libpq-dev

# Install Bundler
RUN gem install bundler

# Copy Gem configuration first (to leverage Docker cache)
COPY Gemfile Gemfile.lock ./

# Install Ruby gems
RUN bundle install

# Copy app code
COPY . .

EXPOSE 3001

# Start Rails server
CMD ["bash", "-c", "rm -f tmp/pids/server.pid && bundle exec rails s -p 3001 -b '0.0.0.0'"]
