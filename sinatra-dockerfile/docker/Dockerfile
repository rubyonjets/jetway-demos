FROM ruby:3.4-bookworm

WORKDIR /app

COPY Gemfile Gemfile.lock ./
RUN bundle install

COPY app.rb config.ru ./

ENV APP_ENV=production RACK_ENV=production
ENV DEMO_GREETING="Hello from Sinatra built with a custom Dockerfile!"
EXPOSE 8080

CMD ["bundle", "exec", "puma", "-b", "tcp://0.0.0.0:8080", "config.ru"]
