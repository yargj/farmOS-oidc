# farmOS with the Drupal "OpenID Connect / OAuth client" module added, for
# single sign-on through an OpenID Connect provider (authentik).
#
# A thin layer on top of the official image, not a rebuild of farmOS: the
# upstream codebase lives in /opt/drupal inside the image (farmOS
# docker/Dockerfile: `cp -rp ${BUILD_PATH} ${DRUPAL_PATH}`), `composer` is still
# there (the production stage derives from the stage that installs it, and sets
# COMPOSER_ALLOW_SUPERUSER=1), and this is the "Community modules" method of
# farmOS docs/hosting/composer.md. Only /opt/drupal changes; web/sites and keys
# stay on the deployment's volumes.
#
# Build:
#   docker build . \
#     --build-arg FARMOS_VERSION=4.1.1 \
#     --build-arg OPENID_CONNECT_VERSION=3.0.0-alpha11 -t farmos-oidc
# CI: .github/workflows/publish-ghcr.yaml
#
# Why 3.0.0-alpha11: the module's 2.x line declares `core_version_requirement:
# ^8.8 || ^9`; the 3.x line declares `^10.3 || ^11` (openid_connect.info.yml on
# each branch), and farmOS 4.x runs Drupal 11 (11.4.15 in farmOS 4.1.1). No
# stable 3.x release exists yet (the latest tag is 3.0.0-alphaN), hence the
# `@alpha` stability flag on the constraint. Composer pulls the module's own
# requirements (drupal/externalauth ^2.0.13, firebase/php-jwt ^7.0.2, from the
# module's composer.json) at the newest versions that satisfy them; the build
# prints what it resolved.
ARG FARMOS_VERSION=4.1.1
FROM farmos/farmos:${FARMOS_VERSION}

ARG OPENID_CONNECT_VERSION=3.0.0-alpha11

# The upstream image ends with `USER www-data`; composer writes under
# /opt/drupal (composer.json, composer.lock, vendor, web/modules), which root
# owns. The files stay root-owned and world-readable: the web server only reads
# them.
USER root

# --update-no-dev: the upstream build used `composer install --no-dev`, so the
# image has no dev packages and this must not add any.
# COMPOSER_HOME is a throw-away directory, so the download cache does not end
# up in the image layer.
# The two `test -f` lines fail the build if the module (or its dependency
# externalauth) did not land where Drupal looks for contributed modules; the
# last line prints the resolved versions into the build log (and fails if one
# is missing from composer.lock).
RUN set -eux; \
    export COMPOSER_HOME="$(mktemp -d)"; \
    cd /opt/drupal; \
    composer require \
      --no-interaction --no-progress --prefer-dist --update-no-dev \
      "drupal/openid_connect:${OPENID_CONNECT_VERSION}@alpha"; \
    rm -rf "${COMPOSER_HOME}"; \
    test -f web/modules/contrib/openid_connect/openid_connect.info.yml; \
    test -f web/modules/contrib/externalauth/externalauth.info.yml; \
    composer show --locked | grep -E '^(drupal/(openid_connect|externalauth)|firebase/php-jwt) '

USER www-data
