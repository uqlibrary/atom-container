#syntax=docker/dockerfile:1
FROM ubuntu:24.04

# Prep sigfried repo
#RUN curl -sL "http://keyserver.ubuntu.com/pks/lookup?op=get&search=0x20F802FE798E6857" | gpg --dearmor | tee /usr/share/keyrings/siegfried-archive-keyring.gpg
#RUN echo "deb [signed-by=/usr/share/keyrings/siegfried-archive-keyring.gpg] https://www.itforarchivists.com/ buster main" | tee -a /etc/apt/sources.list.d/siegfried.list


RUN \
  apt-get update && \
  apt-get -y upgrade
# Get curl ready
RUN  DEBIAN_FRONTEND=noninteractive apt-get install -y curl 
# Enable Sury
RUN curl -sSL https://packages.sury.org/php/README.txt | bash
RUN \
  DEBIAN_FRONTEND=noninteractive apt-get install -y php-common \
  php8.3-common \
  php8.3-cli \
  php8.3-curl \
  php-json \
  php8.3-ldap \
  php8.3-mysql \
  php8.3-opcache \
  php8.3-readline \
  php8.3-xml \
  php8.3-mbstring \
  php8.3-xsl \
  php8.3-zip \
  php8.3-apcu \
  php8.3-memcache \
  php8.3-fpm \
  fop \
  imagemagick \
  ghostscript \
  poppler-utils \
  ffmpeg \
  rsync \
  curl \
  wget \
  mysql-client \
  patch \
  && for tool in php phar phar.phar phpize php-config; do \
       if [ -e "/usr/bin/${tool}8.3" ]; then \
         update-alternatives --set "$tool" "/usr/bin/${tool}8.3"; \
       fi; \
     done
#  siegfried

RUN 

# Fetch atom source
ADD --checksum=sha256:18595358989fa596c92e81658a51dfc4a67aa9a2246c0baaf9c286eab96cde57 https://github.com/uqlibrary/atom/releases/download/2.10.3-20261210-744fcb003cab78dc/atom-2.10.3-20261210-744fcb003cab78dc.tar.gz /atom/
RUN mkdir -p /atom/src && tar -xvf /atom/atom-2.10.3-20261210-744fcb003cab78dc.tar.gz -C /atom/src/ --strip 1

RUN mkdir -p /atom/src/downloads && mkdir -p /atom/src/uploads && mkdir -p /atom/src/cache && mkdir -p /atom/src/log

# Add custom files
COPY ./bootstrap.php /atom/src/
COPY ./entrypoint.sh /atom/src/
#COPY ./atom-fixes/2.10.2/ /atom/src/
COPY ./scripts /atom/scripts
COPY ./images/favicon.ico /atom/src/favicon.ico
COPY ./images/logo.png /atom/src/images/
COPY ./images/logo.png /atom/src/plugins/arDominionB5Plugin/images/

# Setup php
RUN \
  ln -s /usr/sbin/php-fpm8.3 /usr/bin/php-fpm && \
  mkdir -p /usr/local/etc/php && \
  mkdir -p /usr/local/etc/php-fpm.d && \
  rm /etc/php/8.3/fpm/pool.d/www.conf

# Apply our patches
#RUN /atom/src/patch/apply.sh

COPY ./reports/ /atom/src/uq/reports

WORKDIR /atom/src

ENTRYPOINT ["/atom/src/entrypoint.sh"]

CMD ["fpm"]
