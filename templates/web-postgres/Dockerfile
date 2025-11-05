FROM ruby:3.2.2
WORKDIR /usr/src/app

# Install system dependencies
RUN apt-get update -qq && apt-get install -y build-essential libpq-dev nodejs yarn

# Install Bundler
RUN gem install bundler

# Copy Gemfile and Gemfile.lock first to use cache
COPY Gemfile Gemfile.lock ./

# Install Ruby gems
RUN bundle install

# Copy project files
COPY . .

# Expose port
EXPOSE 3000

# Start the Rails server
CMD ["bash", "-c", "rm -f tmp/pids/server.pid && bundle exec rails s -p 3000 -b '0.0.0.0'"]
