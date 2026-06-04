ARG RUBY_IMAGE=ruby:4.0.3-bookworm
FROM ${RUBY_IMAGE}

ARG APP_ROOT=/app
ARG PACKAGES="build-essential"
ARG DEV_TOOLS_PACKAGES='bash git vim curl less'
ARG GEM_SYSTEM_VERSION=4.0.11
ARG BUNDLER_VERSION=4.0.11

RUN apt-get update && \
  apt-get install -y ${PACKAGES} ${DEV_TOOLS_PACKAGES} && \
  apt-get clean all

RUN gem update --system ${GEM_SYSTEM_VERSION} && gem install bundler -v ${BUNDLER_VERSION}

WORKDIR ${APP_ROOT}

ADD . $APP_ROOT
RUN bundle install --jobs $(nproc)

RUN echo "PS1='\[\033[1;31m\](\$APP_ENV) \[\033[1;33m\]\u \[\033[1;34m\]\w\[\033[0;35m\] \[\033[1;36m\]# \[\033[0m\]'" >> $HOME/.bashrc

EXPOSE 4567

CMD ["bundle", "exec", "rackup", "--host", "0.0.0.0", "-p", "4567"]
