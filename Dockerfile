FROM alpine:3.22@sha256:49340b346798875b5592e5d420241f2f9cfba5f47e62ebb1446a1b34734e898f AS fetch
# renovate: datasource=github-release-attachments depName=grocy/grocy
ARG GROCY_VERSION=v4.8.0
ARG GROCY_SHA256=3dab73e239bbd452a1be6bbb0d1c7a1c866936f12e686a5c67077d5306c619e1
RUN apk add --no-cache curl unzip \
 && curl -fsSL -o /tmp/grocy.zip \
      "https://github.com/grocy/grocy/releases/download/${GROCY_VERSION}/grocy_${GROCY_VERSION#v}.zip" \
 && echo "${GROCY_SHA256}  /tmp/grocy.zip" | sha256sum -c - \
 && mkdir /app && unzip -q /tmp/grocy.zip -d /app \
 && chmod -R go-w,a+rX /app

FROM dunglas/frankenphp:1-php8.5-alpine@sha256:2423ae33ccb78af1e83e4815b5776b59e61af1000a5bb707c2cd8b84103e853d
RUN install-php-extensions gd intl opcache \
 && setcap -r /usr/local/bin/frankenphp
COPY Caddyfile /etc/frankenphp/Caddyfile
COPY grocy.ini $PHP_INI_DIR/conf.d/zz-grocy.ini
COPY --from=fetch /app /app
RUN mkdir -p /app/data && chown 65532:65532 /app/data
ENV XDG_DATA_HOME=/tmp/caddy/data XDG_CONFIG_HOME=/tmp/caddy/config
HEALTHCHECK NONE
USER 65532:65532
EXPOSE 8080
