# 05 — LLM local com Ollama

## Instalar

```bash
brew install --cask ollama-app
open -a Ollama          # fica na barra de menus e serve a API em localhost:11434
```

Corre o Ollama **nativo**. No macOS, os contentores não têm acesso à GPU (Metal): um modelo
dentro de Docker ou Podman corre só no CPU e fica várias vezes mais lento.

## Que modelos cabem

No Apple Silicon a memória é partilhada entre CPU e GPU. Regra prática para modelos em Q4:
**~0,6 GB por mil milhões de parâmetros**, mais o contexto.

| RAM do Mac | Confortável | No limite (fecha o resto) |
|---|---|---|
| 16 GB | 7–8B | 14B |
| 24 GB | 7–14B | 20–30B |
| 32 GB | 14–30B | 32B |
| 64 GB+ | 30–70B | 70B |

```bash
ollama pull qwen2.5-coder:14b     # código
ollama pull llama3.1:8b           # geral
ollama pull nomic-embed-text      # embeddings para RAG
ollama list
ollama ps                         # o que está carregado e quanta memória usa
```

## Usar

```bash
ollama run qwen2.5-coder:14b "explica este erro: ..."
curl http://localhost:11434/api/generate -d '{"model":"llama3.1:8b","prompt":"Olá","stream":false}'
```

Também há uma API compatível com OpenAI em `http://localhost:11434/v1`, por isso a maioria
das bibliotecas funciona mudando só o `base_url`:

```python
from openai import OpenAI
client = OpenAI(base_url="http://localhost:11434/v1", api_key="ollama")
r = client.chat.completions.create(model="llama3.1:8b",
                                   messages=[{"role": "user", "content": "Olá"}])
print(r.choices[0].message.content)
```

## A partir de contentores

| Runtime | Endereço do Ollama |
|---|---|
| Docker Desktop | `http://host.docker.internal:11434` |
| Podman | `http://host.containers.internal:11434` |

## Configuração

A app lê variáveis de ambiente definidas com `launchctl` (reinicia a app depois):

```bash
launchctl setenv OLLAMA_KEEP_ALIVE 30m        # quanto tempo o modelo fica em memória
launchctl setenv OLLAMA_HOST 0.0.0.0:11434    # só se quiseres expor na rede local
```

Os modelos ficam em `~/.ollama/models` (podem ocupar dezenas de GB): `ollama rm <modelo>` para limpar.
