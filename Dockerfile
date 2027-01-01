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
# Also adds the custom module in modules/farm_map_qld (see below).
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
# Where composer puts a module depends on the project's installer paths, which
# are not in this repository: the farmOS project places `drupal/log` at
# /opt/drupal/web/modules/log (farmOS docs/development/environment/tests.md),
# not under web/modules/contrib as the dev docs say, so a hard-coded path failed
# the first build. The loop asks composer for the install path and fails the
# build unless it is below the web root (/opt/drupal/web, where Drupal looks
# for modules) and holds the module's .info.yml. The last two commands print
# the resolved versions and the security advisories into the build log;
# `composer audit` only reports (|| true), it does not decide anything.
RUN set -eux; \
    export COMPOSER_HOME="$(mktemp -d)"; \
    cd /opt/drupal; \
    composer require \
      --no-interaction --no-progress --prefer-dist --update-no-dev \
      "drupal/openid_connect:${OPENID_CONNECT_VERSION}@alpha"; \
    rm -rf "${COMPOSER_HOME}"; \
    for pkg in drupal/openid_connect drupal/externalauth; do \
      path="$(composer show --path "${pkg}" | awk '{print $2}')"; \
      echo "${pkg} installed at ${path}"; \
      case "${path}" in \
        /opt/drupal/web/*) ;; \
        *) echo "${pkg} is outside the web root: ${path}" >&2; exit 1 ;; \
      esac; \
      test -f "${path}/$(basename "${pkg}").info.yml"; \
    done; \
    composer show --locked | grep -E '^(drupal/(openid_connect|externalauth|core)|firebase/php-jwt|farmos/farmos) '; \
    composer audit --locked || true

# Custom module farm_map_qld: the Queensland Government satellite WMS as a base
# layer (modules/farm_map_qld). Drupal scans web/modules recursively, so the
# custom/ subdirectory needs no installer path. It is only enabled by the
# deployment (`drush en farm_map_qld`), like openid_connect above.
COPY modules/farm_map_qld /opt/drupal/web/modules/custom/farm_map_qld
RUN chmod -R u=rwX,go=rX /opt/drupal/web/modules/custom/farm_map_qld; \
    test -f /opt/drupal/web/modules/custom/farm_map_qld/farm_map_qld.info.yml

USER www-data
