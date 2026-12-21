# 04 — Odoo 20

**Português** · [English](en/04-odoo.md)

## Opção A: Docker (recomendado)

A imagem oficial `odoo:20.0` já traz o Python certo, o `wkhtmltopdf` (relatórios PDF) e todas
as dependências. Tem versão **arm64** nativa, por isso corre bem com o Docker VMM.

```bash
cd odoo
docker compose up -d
open http://localhost:8069
```

Os ficheiros estão em [`odoo/`](../odoo):

| Ficheiro | Para quê |
|---|---|
| `docker-compose.yml` | Odoo 20 + PostgreSQL 16, portas 8069 e 8072 publicadas só em `127.0.0.1` |
| `config/odoo.conf` | configuração do servidor (muda o `admin_passwd`!) |
| `addons/` | os teus módulos — montados em `/mnt/extra-addons` |

### Desenvolver módulos

```bash
# criar um módulo novo
docker compose exec odoo odoo scaffold meu_modulo /mnt/extra-addons

# actualizar o módulo depois de mudar o código Python/XML
docker compose exec odoo odoo -d minha_db -u meu_modulo --stop-after-init
docker compose restart odoo

# modo de desenvolvimento (recarrega Python e XML ao guardar)
docker compose exec odoo odoo -d minha_db --dev=all
```

Logs: `docker compose logs -f odoo`. Shell do Odoo: `docker compose exec odoo odoo shell -d minha_db`.

Com o Podman funciona igual: `podman compose up -d`.

## Opção B: nativo (para debug directo no IDE)

```bash
git clone --depth 1 -b 20.0 https://github.com/odoo/odoo.git ~/src/odoo20
cd ~/src/odoo20
uv venv -p 3.12
source .venv/bin/activate
export PATH="/opt/homebrew/opt/libpq/bin:$PATH"   # pg_config, para o psycopg2
uv pip install -r requirements.txt
npm install -g rtlcss
brew services start postgresql@16
createuser -s "$USER"
./odoo-bin -d dev --addons-path=addons,~/src/meus-addons --dev=all
```

O `wkhtmltopdf` já não está no Homebrew. Para PDFs no modo nativo, instala a versão 0.12.6
"with patched qt" a partir das releases oficiais do projeto, ou gera os relatórios pela opção A.

## Ligar o Odoo a um LLM local

O compose tem `host.docker.internal` mapeado: dentro do contentor, o Ollama do Mac está em
`http://host.docker.internal:11434`. Ver [05 — LLM com Ollama](05-llm-ollama.md).
