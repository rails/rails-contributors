# The Ruby version lives in .ruby-version, and the Gemfile, CI, the devcontainer
# and the Capistrano deploy read it from there. Only two places are manual:
#
#   * The base image below.
#   * The Ruby installed by hand on the production server (uses RVM).
#
FROM ruby:4.0.10-alpine3.25

# LANG as recommended in the Encoding section of https://hub.docker.com/_/ruby/.
ENV LANG C.UTF-8
ENV PS1 '\w\$ '
ENV BUNDLE_JOBS 4

# openssh-client is handy to check SSH access from within the container.
# curl is used in deployments.
# cmake is needed to compile rugged.
# gcompat is needed by nokogiri.
# git is used by the application itself.
# libffi-dev is needed to compile ffi.
# openssl-dev is needed to compile openssl and rugged.
# pkgconf is needed to compile sqlite3.
# tzdata is needed by the TZinfo gem.
RUN apk --no-cache add --update \
  build-base \
  bash \
  openssh-client \
  cmake \
  curl \
  gcompat \
  git \
  libffi-dev \
  openssl-dev \
  pkgconf \
  vim \
  sqlite \
  tzdata

RUN gem update --system
RUN gem install bundler -v '2.3.17'

WORKDIR /rails-contributors
