# Cleanup
# docker rm -f stilnica; docker image rm -f stilnica_site

# Build the image
# docker build -f ./Dockerfile -t stilnica_site .

# Just run Jekyll automatically (+ npx backend)
# Linux host:
# docker rm -f stilnica; docker run --rm --name stilnica -v $PWD:/site -p 4000:4000 -it stilnica_site
#
# Windows host:
# docker rm -f stilnica; docker run --rm --name stilnica -v .:/site -p 4000:4000 -it stilnica_site

# Connect to an already running container
# docker exec -it stilnica /bin/bash

# Interactive connect
# docker rm -f stilnica; docker run --name stilnica -v $PWD:/site -p 4000:4000 -it stilnica_site /bin/bash
# 
# Run the site inside Docker:
# $ bundle exec jekyll serve --host=0.0.0.0

FROM ruby:2.7
WORKDIR /site
COPY . /site
ENV JEKYLL_ENV=development
RUN printf '%s\n' \
    'deb http://archive.debian.org/debian bullseye main' \
    'deb [check-valid-until=no] http://snapshot.debian.org/archive/debian-security/20260831T235959Z/ bullseye-security main' \
    'deb http://archive.debian.org/debian bullseye-updates main' \
    > /etc/apt/sources.list \
    && rm -f /etc/apt/sources.list.d/* \
    && apt-get -o Acquire::Check-Valid-Until=false update
RUN apt update
RUN curl -sL https://deb.nodesource.com/setup_16.x | bash -
RUN apt-get install -y \
        zlib1g-dev \
        net-tools \
        curl \
        screenfetch \
        nano \
        iproute2 \
        nodejs \
        git \
        wget \
        jq \
        neofetch \
        python3.9 \
        python-is-python3 \
        python3-pip

RUN pip install google-api-python-client oauth2client google-analytics-data python-frontmatter

RUN bundle install
RUN npm install -g netlify-cms-proxy-server
RUN ruby --version
CMD echo "------ IP ADDRESS -----" && \
    ip -4 -o addr show eth0 | awk '{print $4}' && \
    echo "------ IP ADDRESS -----" && \
    echo && echo &&  \
    npx netlify-cms-proxy-server &  \
    bundle exec jekyll serve --host=0.0.0.0 --force_polling --incremental