# 05 — LLM local com Ollama

**Português** · [English](en/05-llm-ollama.md)

## Instalar

```bash
brew install --cask ollama-app
open -a Ollama          # fica na barra de menus e serve a API em localhost:11434
curl -s http://localhost:11434/api/version
```

Corre o Ollama **nativo**. No macOS, os contentores não têm acesso à GPU (Metal): um modelo
dentro de Docker ou Podman corre só no CPU e fica várias vezes mais lento.

## Modelos

### Os que o `install.sh --models` descarrega

| Modelo | Tamanho em disco | Para quê |
|---|---|---|
| `nomic-embed-text` | ~0,3 GB | embeddings para pesquisa semântica / RAG |
| `llama3.1:8b` | ~4,9 GB | uso geral, rápido |
| `qwen2.5-coder:14b` | ~9 GB | código: chat, explicar, rever, editar |
| `qwen2.5-coder:1.5b-base` | ~1 GB | autocomplete no editor (modelo *base*, treinado para *fill-in-the-middle*) |

São ~15 GB no total. A 3 MB/s demora cerca de 1h20. Se a transferência for interrompida,
corre `ollama pull <modelo>` outra vez: retoma onde ficou.

```bash
./scripts/install.sh --models        # descarrega os três
ollama pull llama3.1:8b              # ou um de cada vez
```

Para mudar a lista, edita `OLLAMA_MODELS` no início de [scripts/install.sh](../scripts/install.sh).

### Que tamanhos cabem na tua RAM

No Apple Silicon a memória é partilhada entre CPU e GPU. Regra prática para modelos em Q4
(a quantização por defeito do Ollama): **~0,6 GB por mil milhões de parâmetros**, mais o contexto.

| RAM do Mac | Confortável | No limite (fecha o resto) |
|---|---|---|
| 16 GB | 7–8B | 14B |
| 24 GB | 7–14B | 20–30B |
| 32 GB | 14–30B | 32B |
| 64 GB+ | 30–70B | 70B |

Lembra-te de que as VMs do Docker (6 GB) e do Podman (4 GB) também gastam desta memória.
Com 24 GB e as duas ligadas, fica-te um 14B; para um modelo maior, pára-as primeiro.

## Confirmar que corre na GPU

```bash
ollama run llama3.1:8b "olá" >/dev/null
ollama ps
```

```
NAME           ID              SIZE      PROCESSOR    CONTEXT    RUNNER      UNTIL
llama3.1:8b    46e0c10c039e    5.3 GB    100% GPU     4096       llamacpp    4 minutes from now
```

A coluna **PROCESSOR** tem de dizer `100% GPU`. Se disser `CPU` ou uma mistura (`30%/70% CPU/GPU`),
o modelo não coube na memória da GPU: usa um modelo mais pequeno, reduz o contexto ou fecha as VMs.

### Medir a velocidade

```bash
ollama run llama3.1:8b --verbose "Explica o que é um mutex em 3 frases."
```

No fim aparece `eval rate: NN tokens/s` (velocidade de geração) e `prompt eval rate`
(velocidade a ler o prompt). Acima de ~15 tokens/s é confortável para conversar.

### Resultados medidos (M5 Pro, 24 GB, Ollama 0.40.25)

Medido em dezembro de 2026, com o Docker (6 GB) e o Podman (4 GB) a correr ao mesmo tempo.
Prompt curto em português, média de duas execuções depois de o modelo estar carregado.

| Modelo | Memória (`ollama ps`) | Onde corre | Geração |
|---|---|---|---|
| `llama3.1:8b` | 5,3 GB | 100% GPU | ~58 tokens/s |
| `qwen2.5-coder:14b` | 9,5 GB | 100% GPU | ~31 tokens/s |
| `qwen2.5-coder:1.5b-base` | 1,2 GB | 100% GPU | autocomplete: ~190 ms por sugestão (o 14B demora ~930 ms) |
| `nomic-embed-text` | 0,3 GB | 100% GPU | 768 dimensões, ~0,4 s no primeiro pedido (inclui carregar) |

O 14B (chat) e o 1.5B (autocomplete) ficam carregados ao mesmo tempo: 11,2 GB, tudo na GPU.

O contexto por defeito foi **4096** tokens nos dois modelos de chat. Os teus números vão
variar com o chip, a RAM livre, o tamanho do prompt e o contexto: mede no teu Mac com `--verbose`.

## Usar

### CLI

```bash
ollama run qwen2.5-coder:14b                       # conversa interactiva (/bye para sair)
ollama run qwen2.5-coder:14b "revê: $(cat main.go)"
git diff | ollama run qwen2.5-coder:14b "escreve uma mensagem de commit para este diff"
```

### API REST

```bash
curl http://localhost:11434/api/generate -d '{"model":"llama3.1:8b","prompt":"Olá","stream":false}'
curl http://localhost:11434/api/embed -d '{"model":"nomic-embed-text","input":"texto a indexar"}'
```

### Python (API compatível com OpenAI)

O Ollama expõe `http://localhost:11434/v1` com a mesma forma da API da OpenAI, por isso a
maioria das bibliotecas funciona mudando só o `base_url`:

```bash
uv init llm-teste && cd llm-teste && uv add openai
```

```python
from openai import OpenAI

client = OpenAI(base_url="http://localhost:11434/v1", api_key="ollama")  # a chave é ignorada
r = client.chat.completions.create(
    model="llama3.1:8b",
    messages=[{"role": "user", "content": "Olá"}],
)
print(r.choices[0].message.content)
```

Também há a biblioteca oficial: `uv add ollama` → `ollama.chat(model=..., messages=[...])`.

### A partir de contentores (ex.: Odoo)

| Runtime | Endereço do Ollama |
|---|---|
| Docker Desktop | `http://host.docker.internal:11434` |
| Podman | `http://host.containers.internal:11434` |

O [odoo/docker-compose.yml](../odoo/docker-compose.yml) já mapeia `host.docker.internal`.

## Configuração

A app do Ollama lê variáveis definidas com `launchctl`. Depois de as mudar, sai da app
(barra de menus → Quit Ollama) e abre-a outra vez.

| Variável | Para quê | Exemplo |
|---|---|---|
| `OLLAMA_KEEP_ALIVE` | quanto tempo o modelo fica carregado (defeito 5m) | `30m` |
| `OLLAMA_CONTEXT_LENGTH` | contexto por defeito (mais contexto = mais memória) | `8192` |
| `OLLAMA_MAX_LOADED_MODELS` | quantos modelos ao mesmo tempo na GPU | `1` |
| `OLLAMA_FLASH_ATTENTION` | atenção mais eficiente em memória | `1` |
| `OLLAMA_KV_CACHE_TYPE` | quantizar a cache K/V (com flash attention) | `q8_0` |
| `OLLAMA_MODELS` | pasta dos modelos (ex.: disco externo) | `/Volumes/SSD/ollama` |
| `OLLAMA_HOST` | onde escuta (defeito `127.0.0.1:11434`) | só muda se quiseres expor na rede |

```bash
launchctl setenv OLLAMA_KEEP_ALIVE 30m
launchctl setenv OLLAMA_FLASH_ATTENTION 1
launchctl getenv OLLAMA_KEEP_ALIVE
```

O `launchctl setenv` não sobrevive a um reinício do Mac. Para ser permanente, põe as linhas
no `~/.zshrc.local` e abre o Ollama a partir do terminal, ou cria um LaunchAgent.

Não mudes o `OLLAMA_HOST` para `0.0.0.0` sem necessidade: a API não tem autenticação, e
qualquer pessoa na tua rede passaria a poder usar (e descarregar modelos para) o teu Mac.

## Gerir modelos e espaço

```bash
ollama list                 # modelos instalados e tamanho
ollama show llama3.1:8b     # parâmetros, quantização, contexto máximo, licença
ollama ps                   # carregados agora e quanta memória usam
ollama stop llama3.1:8b     # descarrega da memória já
ollama rm llama3.1:8b       # apaga do disco
du -sh ~/.ollama/models
```
