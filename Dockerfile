
# PHP runtime
FROM dunglas/frankenphp:1-php8.2-alpine AS php-base

RUN apk add --no-cache ca-certificates libcap \
    && update-ca-certificates \
    && setcap -r /usr/local/bin/frankenphp

RUN install-php-extensions \
    pdo_mysql \
    bcmath \
    gd \
    intl \
    zip \
    opcache \
    exif \
    pcntl

WORKDIR /app

COPY Caddyfile /etc/frankenphp/Caddyfile

# Install PHP dependencies
FROM php-base AS vendor

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

COPY composer.json composer.lock ./

RUN composer install \
    --no-dev \
    --no-interaction \
    --prefer-dist \
    --optimize-autoloader \
    --no-scripts

# Build Vite assets
FROM node:20-alpine AS assets

WORKDIR /app

COPY package*.json ./

RUN npm install

COPY . .

RUN npm run build

# Final application image
FROM php-base AS app

WORKDIR /app

COPY . .

COPY --from=vendor /app/vendor ./vendor

COPY --from=assets /app/public/build ./public/build

RUN mkdir -p \
    storage/framework/cache \
    storage/framework/sessions \
    storage/framework/views \
    storage/logs \
    bootstrap/cache \
    && chown -R www-data:www-data storage bootstrap/cache \
    && php artisan package:discover --ansi

ENV APP_ENV=production
ENV APP_DEBUG=false
ENV LOG_CHANNEL=stderr
ENV VIEW_COMPILED_PATH=/tmp/laravel/views

EXPOSE 8080

CMD ["sh", "-c", "mkdir -p /tmp/laravel/views && export SERVER_NAME=\":${PORT:-8080}\" && exec frankenphp run --config /etc/frankenphp/Caddyfile"]
