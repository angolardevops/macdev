# Troubleshooting

[Português](../troubleshooting.md) · **English**

### `brew bundle` hangs at `Password:`

Some casks (Docker Desktop, etc.) need administrator privileges. Type your password in the
terminal where the command is running.

### A Brewfile package fails to download

On a slow network, a download can fail (`Installing mise has failed!`). `install.sh` warns and
carries on. See what is missing and run it again:

```bash
brew bundle check --file=Brewfile --verbose
./scripts/install.sh
```

### `docker: Cannot connect to the Docker daemon`

Docker Desktop isn't running: `open -a Docker` and wait ~20 s. If Podman Desktop has
*Docker compatibility* on, the socket may point at Podman — check `docker context ls`.

### Slow image or `exec format error` in Docker

The image is amd64-only. With Docker VMM it runs under QEMU. Look for an arm64 tag or switch
the engine to *Apple Virtualization framework* with Rosetta (see [03](03-containers.md)).

### `podman machine start` fails after an update

```bash
podman machine stop; podman machine rm -f
podman machine init --cpus 4 --memory 4096 --disk-size 60 && podman machine start
```

(this deletes Podman's images and containers.)

### Odoo starts but `localhost:8069` doesn't answer

The logs show `HTTP service running on 127.0.0.1:8069`: inside the container, Odoo is only
listening on the container's own loopback. Set `http_interface = 0.0.0.0` in `odoo.conf`
(this repository's already does) and `docker compose restart odoo`. The port is still only
reachable from your Mac because the compose file publishes it on `127.0.0.1`.

### `pip install psycopg2` fails with `pg_config not found`

```bash
export PATH="/opt/homebrew/opt/libpq/bin:$PATH"
```

or use `psycopg2-binary` for development.

### A Linux script fails on the Mac (`sed: 1: ...`, `illegal option`)

You are running the BSD tool. Check that `~/.zshrc` puts gnubin in `PATH`
(see [06](06-linux-cli.md)) and open a new terminal. If the script runs with `#!/bin/sh`, it doesn't
read `.zshrc`: use `#!/usr/bin/env bash` and export the `PATH` in the script itself.

### Ollama is slow

- `ollama ps`: if the PROCESSOR column says CPU, the model didn't fit in GPU memory —
  use a smaller model or a smaller quantization (q4_K_M).
- Stop the container VMs you aren't using.
- Don't run Ollama inside Docker on a Mac.

### Low free memory

```bash
btop                        # see who is using it
podman machine stop         # frees ~4 GB
ollama stop <model>         # unloads the model
```
