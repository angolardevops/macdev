# 04 — Odoo 20

[Português](../04-odoo.md) · **English**

## Option A: Docker (recommended)

The official `odoo:20.0` image already ships the right Python, `wkhtmltopdf` (PDF reports)
and every dependency. It has a native **arm64** build, so it runs well on Docker VMM.

```bash
cd odoo
docker compose up -d
open http://localhost:8069
```

The files are in [`odoo/`](../../odoo):

| File | What for |
|---|---|
| `docker-compose.yml` | Odoo 20 + PostgreSQL 16, ports 8069 and 8072 bound to `127.0.0.1` |
| `config/odoo.conf` | server configuration (change `admin_passwd`!) |
| `addons/` | your modules — mounted at `/mnt/extra-addons` |

### Developing modules

```bash
# create a new module
docker compose exec odoo odoo scaffold my_module /mnt/extra-addons

# upgrade the module after changing its Python/XML
docker compose exec odoo odoo -d my_db -u my_module --stop-after-init
docker compose restart odoo

# development mode (reloads Python and XML on save)
docker compose exec odoo odoo -d my_db --dev=all
```

Logs: `docker compose logs -f odoo`. Odoo shell: `docker compose exec odoo odoo shell -d my_db`.

It works the same with Podman: `podman compose up -d`.

## Option B: native (for debugging straight from the IDE)

```bash
git clone --depth 1 -b 20.0 https://github.com/odoo/odoo.git ~/src/odoo20
cd ~/src/odoo20
uv venv -p 3.12
source .venv/bin/activate
export PATH="/opt/homebrew/opt/libpq/bin:$PATH"   # pg_config, for psycopg2
uv pip install -r requirements.txt
npm install -g rtlcss
brew services start postgresql@16
createuser -s "$USER"
./odoo-bin -d dev --addons-path=addons,~/src/my-addons --dev=all
```

`wkhtmltopdf` is no longer in Homebrew. For PDFs in native mode, install version 0.12.6
"with patched qt" from the project's official releases, or render reports with option A.

## Connecting Odoo to a local LLM

The compose file maps `host.docker.internal`: inside the container, the Mac's Ollama is at
`http://host.docker.internal:11434`. See [05 — LLM with Ollama](05-llm-ollama.md).
