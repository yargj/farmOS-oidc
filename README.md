# farmos-oidc

The official [farmOS](https://farmos.org) Docker image plus the Drupal
[OpenID Connect / OAuth client](https://www.drupal.org/project/openid_connect)
module, so farmOS can log users in through an OpenID Connect provider
(authentik in the home lab).

The image also carries the custom module `modules/farm_map_qld`, which adds the
Queensland Government whole-of-state satellite imagery (a public WMS, no key)
as a base layer on every farmOS map. Raise `image_revision` in the workflow
when `modules/` changes.

The `Dockerfile` adds the module with `composer require` on top of
`farmos/farmos:<version>`; it does not rebuild farmOS. The module is not enabled
or configured here: that happens in the deployment.

## Publish an image

1. Enable Actions for the repository.
2. Actions > "Publish farmOS with OpenID Connect to GHCR" > Run workflow. The
   defaults are the farmOS and module versions named in the workflow; override
   them to build another pair.
3. The job summary shows `ghcr.io/<owner>/farmos:<tag>`, its digest, and the
   package versions composer resolved (module, `externalauth`, `php-jwt`,
   Drupal core, farmOS).
4. The first push creates a private package. Make it public (Packages > farmos >
   Package settings > Change visibility) if the cluster pulls anonymously.
5. Deploy it pinned by digest: `ghcr.io/<owner>/farmos:<tag>@sha256:...`.

## Updating

- **New farmOS release:** run the workflow with the new `farmos_version` (check
  the farmOS changelog; a minor release needs `drush updb`).
- **New module release:** run it with the new `openid_connect_version`. Only
  `3.x` supports Drupal 10.3 and 11; at the time of writing the newest tag is
  `3.0.0-alpha11` and there is no stable 3.x release.

## Local build

```
docker build . \
  --build-arg FARMOS_VERSION=4.1.1 \
  --build-arg OPENID_CONNECT_VERSION=3.0.0-alpha11 \
  -t farmos-oidc
```

Not built or run yet when this repository was created; the first workflow run is
the first real test.
