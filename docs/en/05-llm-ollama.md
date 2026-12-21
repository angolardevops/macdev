# 05 — Local LLMs with Ollama

[Português](../05-llm-ollama.md) · **English**

## Install

```bash
brew install --cask ollama-app
open -a Ollama          # sits in the menu bar and serves the API on localhost:11434
curl -s http://localhost:11434/api/version
```

Run Ollama **natively**. On macOS, containers can't reach the GPU (Metal): a model inside
Docker or Podman runs on the CPU only and is several times slower.

## Models

### The ones `install.sh --models` downloads

| Model | Size on disk | What for |
|---|---|---|
| `nomic-embed-text` | ~0.3 GB | embeddings for semantic search / RAG |
| `llama3.1:8b` | ~4.9 GB | general use, fast |
| `qwen2.5-coder:14b` | ~9 GB | code: chat, explanation, review, edits |
| `qwen2.5-coder:1.5b-base` | ~1 GB | editor autocomplete (a *base* model, trained for *fill-in-the-middle*) |

That's ~15 GB in total. At 3 MB/s it takes about 1h20. If the download is interrupted,
run `ollama pull <model>` again: it resumes where it stopped.

```bash
./scripts/install.sh --models        # downloads all three
ollama pull llama3.1:8b              # or one at a time
```

To change the list, edit `OLLAMA_MODELS` at the top of [scripts/install.sh](../../scripts/install.sh).

### What sizes fit in your RAM

On Apple Silicon, memory is shared between CPU and GPU. Rule of thumb for Q4 models
(Ollama's default quantization): **~0.6 GB per billion parameters**, plus the context.

| Mac RAM | Comfortable | At the limit (close everything else) |
|---|---|---|
| 16 GB | 7–8B | 14B |
| 24 GB | 7–14B | 20–30B |
| 32 GB | 14–30B | 32B |
| 64 GB+ | 30–70B | 70B |

Remember that the Docker (6 GB) and Podman (4 GB) VMs come out of the same memory.
With 24 GB and both running, a 14B model is what's left; for a bigger one, stop them first.

## Check that it runs on the GPU

```bash
ollama run llama3.1:8b "hello" >/dev/null
ollama ps
```

```
NAME           ID              SIZE      PROCESSOR    CONTEXT    RUNNER      UNTIL
llama3.1:8b    46e0c10c039e    5.3 GB    100% GPU     4096       llamacpp    4 minutes from now
```

The **PROCESSOR** column must say `100% GPU`. If it says `CPU` or a split (`30%/70% CPU/GPU`),
the model didn't fit in GPU memory: use a smaller model, reduce the context or stop the VMs.

### Measure speed

```bash
ollama run llama3.1:8b --verbose "Explain what a mutex is in 3 sentences."
```

At the end you get `eval rate: NN tokens/s` (generation speed) and `prompt eval rate`
(prompt reading speed). Above ~15 tokens/s is comfortable for chatting.

### Measured results (M5 Pro, 24 GB, Ollama 0.40.25)

Measured in December 2026, with Docker (6 GB) and Podman (4 GB) running at the same time.
Short Portuguese prompt, average of two runs after the model was loaded.

| Model | Memory (`ollama ps`) | Runs on | Generation |
|---|---|---|---|
| `llama3.1:8b` | 5.3 GB | 100% GPU | ~58 tokens/s |
| `qwen2.5-coder:14b` | 9.5 GB | 100% GPU | ~31 tokens/s |
| `qwen2.5-coder:1.5b-base` | 1.2 GB | 100% GPU | autocomplete: ~190 ms per suggestion (the 14B takes ~930 ms) |
| `nomic-embed-text` | 0.3 GB | 100% GPU | 768 dimensions, ~0.4 s on the first request (includes loading) |

The 14B (chat) and the 1.5B (autocomplete) stay loaded together: 11.2 GB, all on the GPU.

The default context was **4096** tokens for both chat models. Your numbers will vary with
the chip, free RAM, prompt size and context: measure on your own Mac with `--verbose`.

## Usage

### CLI

```bash
ollama run qwen2.5-coder:14b                       # interactive chat (/bye to quit)
ollama run qwen2.5-coder:14b "review: $(cat main.go)"
git diff | ollama run qwen2.5-coder:14b "write a commit message for this diff"
```

### REST API

```bash
curl http://localhost:11434/api/generate -d '{"model":"llama3.1:8b","prompt":"Hello","stream":false}'
curl http://localhost:11434/api/embed -d '{"model":"nomic-embed-text","input":"text to index"}'
```

### Python (OpenAI-compatible API)

Ollama exposes `http://localhost:11434/v1` with the same shape as the OpenAI API, so most
libraries work by changing only the `base_url`:

```bash
uv init llm-test && cd llm-test && uv add openai
```

```python
from openai import OpenAI

client = OpenAI(base_url="http://localhost:11434/v1", api_key="ollama")  # the key is ignored
r = client.chat.completions.create(
    model="llama3.1:8b",
    messages=[{"role": "user", "content": "Hello"}],
)
print(r.choices[0].message.content)
```

There is also the official library: `uv add ollama` → `ollama.chat(model=..., messages=[...])`.

### From containers (e.g. Odoo)

| Runtime | Ollama address |
|---|---|
| Docker Desktop | `http://host.docker.internal:11434` |
| Podman | `http://host.containers.internal:11434` |

[odoo/docker-compose.yml](../../odoo/docker-compose.yml) already maps `host.docker.internal`.

## Configuration

The Ollama app reads variables set with `launchctl`. After changing them, quit the app
(menu bar → Quit Ollama) and open it again.

| Variable | What for | Example |
|---|---|---|
| `OLLAMA_KEEP_ALIVE` | how long a model stays loaded (default 5m) | `30m` |
| `OLLAMA_CONTEXT_LENGTH` | default context (more context = more memory) | `8192` |
| `OLLAMA_MAX_LOADED_MODELS` | how many models on the GPU at once | `1` |
| `OLLAMA_FLASH_ATTENTION` | more memory-efficient attention | `1` |
| `OLLAMA_KV_CACHE_TYPE` | quantize the K/V cache (with flash attention) | `q8_0` |
| `OLLAMA_MODELS` | models folder (e.g. an external drive) | `/Volumes/SSD/ollama` |
| `OLLAMA_HOST` | listen address (default `127.0.0.1:11434`) | only change it to expose on the network |

```bash
launchctl setenv OLLAMA_KEEP_ALIVE 30m
launchctl setenv OLLAMA_FLASH_ATTENTION 1
launchctl getenv OLLAMA_KEEP_ALIVE
```

`launchctl setenv` doesn't survive a reboot. To make it permanent, put the lines in
`~/.zshrc.local` and start Ollama from the terminal, or create a LaunchAgent.

Don't set `OLLAMA_HOST` to `0.0.0.0` unless you need to: the API has no authentication, and
anyone on your network could then use (and download models onto) your Mac.

## Managing models and disk space

```bash
ollama list                 # installed models and their size
ollama show llama3.1:8b     # parameters, quantization, max context, license
ollama ps                   # loaded right now and how much memory they use
ollama stop llama3.1:8b     # unload from memory now
ollama rm llama3.1:8b       # delete from disk
du -sh ~/.ollama/models
```
