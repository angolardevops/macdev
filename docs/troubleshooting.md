# Resolução de problemas

**Português** · [English](en/troubleshooting.md)

### `brew bundle` fica parado em `Password:`

Alguns casks (Docker Desktop, etc.) precisam de privilégios de administrador. Escreve a tua
password no terminal onde o comando está a correr.

### Um pacote do Brewfile falha a transferência

Com a rede lenta, uma transferência pode falhar (`Installing mise has failed!`). O `install.sh`
avisa e continua. Vê o que falta e corre-o outra vez:

```bash
brew bundle check --file=Brewfile --verbose
./scripts/install.sh
```

### `docker: Cannot connect to the Docker daemon`

O Docker Desktop não está a correr: `open -a Docker` e espera ~20 s. Se o Podman Desktop tiver
a *Docker compatibility* ligada, o socket pode apontar para o Podman — vê `docker context ls`.

### Imagem lenta ou `exec format error` no Docker

A imagem é só amd64. Com o Docker VMM corre em QEMU. Procura uma tag arm64 ou muda o motor
para *Apple Virtualization framework* com Rosetta (ver [03](03-contentores.md)).

### `podman machine start` falha depois de uma actualização

```bash
podman machine stop; podman machine rm -f
podman machine init --cpus 4 --memory 4096 --disk-size 60 && podman machine start
```

(apaga as imagens e contentores do Podman.)

### O Odoo arranca mas `localhost:8069` não responde

Nos logs aparece `HTTP service running on 127.0.0.1:8069`: dentro do contentor o Odoo está a
escutar só no loopback do próprio contentor. Põe `http_interface = 0.0.0.0` no `odoo.conf`
(o deste repositório já tem) e `docker compose restart odoo`. A porta continua só acessível
no teu Mac porque o compose a publica em `127.0.0.1`.

### `pip install psycopg2` falha com `pg_config not found`

```bash
export PATH="/opt/homebrew/opt/libpq/bin:$PATH"
```

ou usa `psycopg2-binary` para desenvolvimento.

### Um script de Linux falha no Mac (`sed: 1: ...`, `illegal option`)

Estás a usar a ferramenta BSD. Confirma que o `~/.zshrc` põe o gnubin no PATH
(ver [06](06-cli-linux.md)) e abre um terminal novo. Se o script corre com `#!/bin/sh`, não lê
o `.zshrc`: usa `#!/usr/bin/env bash` e exporta o PATH no próprio script.

### O Ollama está lento

- `ollama ps`: se a coluna PROCESSOR disser CPU, o modelo não coube na memória da GPU —
  usa um modelo menor ou uma quantização menor (q4_K_M).
- Pára as VMs de contentores que não estás a usar.
- Não corras o Ollama dentro de Docker no Mac.

### Pouca memória livre

```bash
btop                        # ver quem está a usar
podman machine stop         # liberta ~4 GB
ollama stop <modelo>        # descarrega o modelo
```
