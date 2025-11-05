FROM ruby:3.2.2
WORKDIR /usr/src/app

# Install system dependencies
RUN apt-get update -qq && apt-get install -y build-essential default-libmysqlclient-dev

# Install Bundler
RUN gem install bundler

# Copy Gem configuration first
COPY Gemfile Gemfile.lock ./

# Install Ruby gems
RUN bundle install

# Copy entire app
COPY . .

EXPOSE 3001

# Run Rails API server
CMD ["bash", "-c", "rm -f tmp/pids/server.pid && bundle exec rails s -p 3001 -b '0.0.0.0'"]
