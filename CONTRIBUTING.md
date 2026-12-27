# Contributing to LLMCheck Data

LLMCheck runs no benchmarks of its own. Every measured row in this dataset is either a published figure (`sourced`) or one person's run (`community`), and community runs come from people like you.

## How a benchmark gets into the index

1. **Measure.** Run [`tools/llmcheck-bench.sh`](tools/llmcheck-bench.sh) on a GGUF file (llama.cpp) or an MLX model you already have, or follow the manual steps at [llmcheck.net/contribute](https://llmcheck.net/contribute) (Ollama, LM Studio, llama.cpp, mlx-lm).
2. **Submit** through the [Benchmark submission form](../../issues/new?template=benchmark-submission.yml). The raw output paste is required: it is how a number gets checked. No GitHub account? Email the same details to llmcheck@protonmail.com and say whether we may post them as a public issue, because every community row needs a public link.
3. **Review.** The paste is checked against the figures, and the run against the memory-bandwidth ceiling for that chip and model and against the index's estimate. A result far from the estimate gets a question, not an automatic rejection.
4. **Publication.** An accepted run becomes one `community` row on llmcheck.net, with the issue as its source, in a data release. The issue is then closed with a link to the row. This repository is synced from the site, so the row reaches `data/benchmarks.json` and `data/benchmarks.csv` here a little later.

There is no fixed turnaround: one person maintains the index. The [site changelog](https://llmcheck.net/changelog) lists every data release.

## What makes a row usable

A row needs all of these:

- **Chip, GPU cores and unified memory.** Some configurations of one chip have less memory bandwidth (the 36 GB M5 Max has 460 GB/s, not 614), so the exact configuration matters.
- **The exact model build**: file name, Hugging Face repo or Ollama tag.
- **The quantization**, as the file names it. If you cannot tell, write `unstated`; the index never guesses one.
- **The runtime and its exact version or build**: speeds change between releases.
- **The prompt depth** of every speed figure: how many tokens were already in the context.
- **Plain decode with speculative decoding off** (no MTP heads, no draft model, no n-gram drafting). See below.
- **The median of your repeats**, with any warm-up run left out.

## Speculative decoding (MTP, draft models)

Drafting can make generation much faster, but how much depends on the text: code drafts well, prose less so. The index therefore ranks and estimates on plain decode only. A drafted figure is recorded next to a plain figure **from the same sitting**, with its method (MTP / DFlash / EAGLE-3 / draft model / n-gram) and workload (code or chat), and it never sets a leaderboard figure.

- **Ollama:** `/set parameter draft_num_predict 0` turns drafting off on Ollama's llama.cpp engine, which runs tags that name a GGUF quant (`qwen3.6:35b-a3b-q4_K_M`): use one of those. Tags with no quant in the name run on Ollama's MLX engine on Apple Silicon (since 0.40.0), which as of 0.40.26 drafts whenever the model ships a draft head and ignores `draft_num_predict`. Ollama has drafted Gemma 4 with MTP by default on Apple Silicon since 0.31.1, and its `-mtp` tags carry draft heads (their Modelfile sets `draft_num_predict 2`).
- **llama.cpp:** llama-bench never drafts. For a drafted figure, run `llama-server` with `--spec-type draft-mtp` (models with MTP heads) or `-md draft.gguf --spec-type draft-simple` (a draft model alone does not draft: `--spec-type` defaults to none), and copy its `eval time` and `draft acceptance` log lines.
- **mlx-lm:** `mlx_lm.benchmark` never drafts; `mlx_lm.generate --draft-model <repo>` does.
- **LM Studio:** leave Speculative Decoding (the draft model setting) off for the plain figure.

## One sitting is one row

A sitting is one Mac, one runtime build and one model checkpoint, however many runs it logs. It becomes one row, at its shortest context. A different day, machine, runtime build or checkpoint is a new sitting, and a new row. This keeps one prolific submitter from setting a model's figure ([methodology](https://llmcheck.net/methodology#sessions)).

## Clean runs

- **Plugged in**, with Low Power Mode off: Apple says a MacBook Pro performs the same on battery, but an Energy Mode set to Low Power on battery (System Settings > Battery) slows it.
- **Other heavy apps closed**: browsers and Electron apps share the same unified memory.
- **Default settings**, or note what you changed (context length, KV-cache type, `iogpu.wired_limit_mb`).

## Provenance and credit

Every row is labelled `sourced` (published by a vendor, or by a press review that documents its setup), `community` (one person's run) or `estimated` (calculated with the [published formula](https://llmcheck.net/methodology#estimation)). A community row carries the submission's URL as its source. That link is your credit; the data files do not name you. By submitting, you agree to contribute your result under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), the licence of the whole dataset. The code in `tools/` is MIT-licensed.

## Report a mistake

Use the [Data correction form](../../issues/new?template=data-correction.yml) or email llmcheck@protonmail.com. Say which row, field or page is wrong, what it should say, and link the source that shows it. What we have corrected so far is listed at [llmcheck.net/corrections](https://llmcheck.net/corrections).

For anything else, see [llmcheck.net/about](https://llmcheck.net/about#contact).
