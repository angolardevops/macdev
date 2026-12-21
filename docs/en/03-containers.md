# 03 — Containers: Docker Desktop (Docker VMM) and Podman

[Português](../03-contentores.md) · **English**

On macOS, Linux containers always run inside a VM. Docker Desktop and Podman each have
their own VM and can coexist.

## Docker Desktop with Docker VMM

**Docker VMM** is Docker's hypervisor for Apple Silicon. It boots and does file I/O
faster than the Apple Virtualization framework.

1. Open Docker Desktop (`open -a Docker`) and accept the terms.
2. **Settings → General → Virtual Machine Options → Docker VMM**.
3. **Settings → Resources**: 6 GB of memory and 6 CPUs are enough for Odoo + Postgres + services.
4. *Apply & restart*.

Check:

```bash
docker info --format 'CPUs={{.NCPU}} Mem={{.MemTotal}} Kernel={{.KernelVersion}}'
grep EngineTypeMac ~/Library/Group\ Containers/group.com.docker/settings-store.json
# "EngineTypeMac": "docker-vmm"
# (macOS may ask whether Terminal can "access data from other apps": answer in the dialog)
```

### Limitation: no Rosetta

With Docker VMM, **amd64-only** images run under QEMU (slow emulation), not Rosetta.
Before picking an image, check that it has arm64:

```bash
docker manifest inspect odoo:20.0 | jq -r '.manifests[].platform | "\(.os)/\(.architecture)"'
```

If you really need amd64 images, switch to *Apple Virtualization framework* and enable
*Use Rosetta for x86_64/amd64 emulation*.

### Useful commands

```bash
docker system df              # disk usage
docker system prune -a        # remove stopped containers/unused images (careful)
docker compose up -d && docker compose logs -f
docker context ls             # contexts (desktop-linux, podman, …)
```

## Podman

Daemonless, *rootless* by default and compatible with the Docker CLI.

```bash
brew install podman
brew install --cask podman-desktop
podman machine init --cpus 4 --memory 4096 --disk-size 60
podman machine start
podman run --rm quay.io/podman/hello
```

`podman compose` uses `docker-compose` (shipped with Docker Desktop) or `podman-compose`.

## Running both without conflicts

| Problem | Solution |
|---|---|
| Both want `/var/run/docker.sock` | In Podman Desktop, **turn off** *Settings → Docker compatibility* while you use Docker Desktop |
| Memory | Together, the VMs should stay under ~40% of RAM if you also run LLMs |
| Which one am I using? | `docker` → Docker Desktop; `podman` → Podman. Don't `alias docker=podman` with both installed |
| Ports | Both publish on `localhost`: don't start the same compose project in both |

Stopping a VM you don't need frees all its memory:

```bash
podman machine stop
osascript -e 'quit app "Docker"'
```

## Alternative: OrbStack

[OrbStack](https://orbstack.dev) (`brew install --cask orbstack`) replaces Docker Desktop with
less memory and faster startup. It is paid for commercial use.
