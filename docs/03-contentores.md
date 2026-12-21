# 03 — Contentores: Docker Desktop (Docker VMM) e Podman

**Português** · [English](en/03-containers.md)

No macOS os contentores Linux correm sempre dentro de uma VM. O Docker Desktop e o Podman
têm cada um a sua VM e podem coexistir.

## Docker Desktop com Docker VMM

O **Docker VMM** é o hipervisor da Docker para Apple Silicon. Arranca e faz I/O de ficheiros
mais depressa do que o Apple Virtualization framework.

1. Abre o Docker Desktop (`open -a Docker`) e aceita os termos.
2. **Settings → General → Virtual Machine Options → Docker VMM**.
3. **Settings → Resources**: 6 GB de memória e 6 CPUs chegam para Odoo + Postgres + serviços.
4. *Apply & restart*.

Confirma:

```bash
docker info --format 'CPUs={{.NCPU}} Mem={{.MemTotal}} Kernel={{.KernelVersion}}'
grep EngineTypeMac ~/Library/Group\ Containers/group.com.docker/settings-store.json
# "EngineTypeMac": "docker-vmm"
# (o macOS pode pedir para o Terminal "aceder a dados de outras apps": responde na janela)
```

### Limitação: sem Rosetta

Com o Docker VMM, as imagens só **amd64** correm em QEMU (emulação lenta), não em Rosetta.
Antes de escolher uma imagem, vê se tem arm64:

```bash
docker manifest inspect odoo:20.0 | jq -r '.manifests[].platform | "\(.os)/\(.architecture)"'
```

Se precisas muito de imagens amd64, muda para *Apple Virtualization framework* e activa
*Use Rosetta for x86_64/amd64 emulation*.

### Comandos úteis

```bash
docker system df              # espaço usado
docker system prune -a        # limpa imagens/contentores parados (cuidado)
docker compose up -d && docker compose logs -f
docker context ls             # contextos (desktop-linux, podman, …)
```

## Podman

Sem daemon, *rootless* por defeito e compatível com a CLI do Docker.

```bash
brew install podman
brew install --cask podman-desktop
podman machine init --cpus 4 --memory 4096 --disk-size 60
podman machine start
podman run --rm quay.io/podman/hello
```

`podman compose` usa o `docker-compose` (vem com o Docker Desktop) ou o `podman-compose`.

## Usar os dois sem conflitos

| Problema | Solução |
|---|---|
| Os dois querem o `/var/run/docker.sock` | No Podman Desktop, **desliga** *Settings → Docker compatibility* enquanto usares o Docker Desktop |
| Memória | Somadas, as VMs não devem passar de ~40% da RAM se também usas LLMs |
| Qual estou a usar? | `docker` → Docker Desktop; `podman` → Podman. Não faças `alias docker=podman` com os dois instalados |
| Portas | Os dois publicam em `localhost`: não arranques o mesmo compose nos dois |

Parar uma VM quando não precisas dela liberta a RAM toda:

```bash
podman machine stop
osascript -e 'quit app "Docker"'
```

## Alternativa: OrbStack

O [OrbStack](https://orbstack.dev) (`brew install --cask orbstack`) substitui o Docker Desktop com
menos memória e arranque mais rápido. É pago para uso comercial.
