# OAN Frappe image

The Containerfile and entrypoint scripts the OAN Frappe services build their image from. Vendored from
[frappe/frappe_docker](https://github.com/frappe/frappe_docker) `images/layered` at
`632dc485163f444c053b75e0195b99503ad84b8b` (Dec 17 2026, MIT, see `LICENSE.frappe_docker`), so an upstream
change reaches our images only when we bump it here.

Build, from a service repo (the apps to install go in `apps.json`):

```shell
FRAPPE_BRANCH=v16.56.0 image/build.sh apps.json registry/name:tag
```

`build.sh` also runs the image as its default user and fails if it finds files in `/usr/local`, `/templates`
or the bench apps that the user cannot read.

## Requirements

This version includes the Dec 14 2026 realtime refactor: `resources/core/check-backend.js` runs before Socket.IO
starts and refuses to start without `webserver_host` and `webserver_port` in `common_site_config.json`. Deploy it
with `frappe-service` 8.0.91-oan.8 or later, which sets both, and Frappe v16.53.0 or newer.

## Bumping to a newer frappe_docker

Copy `images/layered/Containerfile` and `resources/` over together, keep the `chmod` and the smoke test in
`build.sh`, and update the ref above. Several upstream `COPY` lines have no `--chmod`, so they keep the source
modes; that is why `build.sh` normalises them.

The `FROM frappe/build` and `frappe/base` tags are published by Frappe and can still move; pin them by
digest if that matters.
