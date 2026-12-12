FROM public.ecr.aws/lambda/ruby:3.4

WORKDIR ${LAMBDA_TASK_ROOT}
ENV RAILS_ENV=production BUNDLE_PATH=vendor/bundle BUNDLE_FROZEN=true

COPY Gemfile Gemfile.lock ./
RUN dnf install -y gcc gcc-c++ make libyaml-devel openssl-devel && dnf clean all \
    && gem install bundler -v 2.7.2 --no-document \
    && bundle install

COPY app ./app
COPY config ./config
COPY enqueue/handler.rb ./enqueue/handler.rb
CMD ["enqueue/handler.EnqueueJob.call"]
