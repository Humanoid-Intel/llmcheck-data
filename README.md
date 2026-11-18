# LLMCheck Data

**Open dataset of local-LLM speed on Apple Silicon Macs: the model catalog, every benchmark row with its provenance, and the Mac configurations behind [llmcheck.net](https://llmcheck.net).**

![license](https://img.shields.io/badge/license-CC%20BY%204.0-lightgrey.svg) ![data version](https://img.shields.io/badge/data%20version-2026--11--18-blue.svg) ![models](https://img.shields.io/badge/models-130-blue.svg) ![benchmark rows](https://img.shields.io/badge/benchmark%20rows-620-blue.svg)

Data version **2026-11-18** (published on llmcheck.net on 19 November 2026). The canonical copies live at [llmcheck.net/data](https://llmcheck.net/data/) and are updated first; this repository is synced after each data release. The `version` field inside each JSON file is the dataset date. What changed: [CHANGELOG.md](CHANGELOG.md).

## What is in it

| | |
|---|---|
| Catalog | 130 open-weight models, each traceable to a primary source (a Hugging Face model card or the lab's own announcement) |
| Benchmark rows | 620 rows for 122 models on 18 Apple chips, across 6 runtimes |
| Measured | 320 rows (73 sourced + 247 community) covering 61 models |
| Estimated | 300 rows from the published formula ([methodology](https://llmcheck.net/methodology#estimation)) |
| Mac configurations | 54 |

## Provenance

LLMCheck is an index, not a lab: it runs no benchmarks of its own. Every row carries one of three labels. The policy, as it ships inside `benchmarks.json`:

> Each row carries provenance: 'sourced' (a published figure from an accountable source — a vendor's model card or announcement, or an independent press review that documents its setup — source URL attached), 'community' (one person's run: a blog post, forum thread or benchmark submission — source URL attached), or 'estimated' (derived from the LLMCheck estimation model — memory-bandwidth scaling + quantization math; see https://llmcheck.net/methodology#estimation). No figure is claimed as first-party measured.

Three rules follow from it:

- A quant the source did not state is recorded as `unstated`, never guessed.
- One sitting (one Mac, one runtime build, one checkpoint) is one row, entered at its shortest context ([methodology](https://llmcheck.net/methodology#sessions)).
- Speculative-decoding speeds (MTP heads, draft models) are a different workload and are never entered as plain-decode rows. Where a source gives both, the drafted figure sits in the row's `spec` field (16 rows) and is never used for rankings, scores or estimates.

How the leaderboard picks the one figure it quotes for each model, and how estimates are computed: [llmcheck.net/methodology](https://llmcheck.net/methodology).

## Files

| File | Contents |
|---|---|
| [`data/models.json`](data/models.json) | The catalog: 130 open-weight models with LLMCheck Score components, minimum unified memory, licence, tags, and the speed the leaderboard quotes with its provenance. |
| [`data/benchmarks.json`](data/benchmarks.json) | 620 model × chip × quant speed rows, each with provenance and source; the estimation methodology and provenance policy ship inside the file. |
| [`data/benchmarks.csv`](data/benchmarks.csv) | The same 620 rows as CSV (24 columns, provenance and source included). |
| [`data/macs.json`](data/macs.json) | 54 Mac configurations: chip, RAM, per-configuration memory bandwidth, condition and Apple list price with its check date. |
| [`data/v1/`](data/v1) | `benchmarks.json`, `models.json`: the July 2026 field set (stable schema), filled from the current data. The main files may gain fields; these will not. |
| [`tools/llmcheck-bench.sh`](tools/llmcheck-bench.sh) | Contributor benchmark script (MIT): plain decode + prefill on your Mac, prints a filled submission. |
| [`CHANGELOG.md`](CHANGELOG.md) | What changed in each sync. |

## Fields

`data/benchmarks.json` rows (the last column counts the rows that carry each field):

| Field | Meaning | Rows |
|---|---|---|
| `chip` | Apple chip | 620 |
| `date` | when the figure was published or estimated | 620 |
| `engine` | runtime | 620 |
| `model` | model name, as in models.json | 620 |
| `params` | parameter count as published | 620 |
| `provenance` | `sourced`, `community` or `estimated` | 620 |
| `quant` | quantization as the source names it (`unstated` when it did not say) | 620 |
| `tps` | plain-decode tokens per second | 620 |
| `ram` | unified memory of the Mac in GB (null when the source did not say) | 601 |
| `source` | URL of the source (null for estimates) | 320 |
| `note` | free-text note (setup details, caveats) | 304 |
| `context` | prompt context of the run, as the source describes it | 284 |
| `prefillCtx` | prompt depth of `prefillTps`, e.g. `8k` | 193 |
| `prefillTps` | prompt-processing tok/s (same session) | 193 |
| `ctxTps` | plain-decode tok/s at deeper prompt depths, keyed `4k`, `8k`, `16k`, `32k`, `64k`, `128k` (same session as `tps`) | 165 |
| `ttft` | time to first token in seconds (measured rows only; estimates carry none) | 151 |
| `anchor` | `false` = displayed, but never used to anchor estimates (unmerged PR, custom loader, approximate or anonymous run) | 53 |
| `bpw` | bits per weight the source states; beats the quant label when costing the row | 32 |
| `spec` | same-session speculative-decoding figure `{tps, method, workload}`; never used for rankings, scores or estimates | 16 |
| `binned` | `true` = a lower-bandwidth configuration of its chip (36 GB M5 Max, 16 GB M6) | 8 |
| `ssdStreamed` | `true` = weights streamed from SSD; displayed, never an anchor | 1 |

`data/models.json` models:

| Field | Meaning | Models |
|---|---|---|
| `capScore` | capability component of the LLMCheck Score (0-50) | 130 |
| `company` | lab | 130 |
| `context` | maximum context (thousands of tokens) | 130 |
| `desc` | one-line description | 130 |
| `dl` | download / runtime link | 130 |
| `hf` | Hugging Face link | 130 |
| `id` | stable identifier | 130 |
| `isMoE` | mixture-of-experts model | 130 |
| `license` | licence name | 130 |
| `minRam` | minimum unified memory in GB (weights + ~2 GB runtime) | 130 |
| `name` | display name | 130 |
| `params` | total parameters (billions) | 130 |
| `size` | size label | 130 |
| `tags` | use-case tags | 130 |
| `tps` | the speed the leaderboard quotes (reference-row rule) | 122 |
| `tpsProvenance` | provenance of `tps` | 122 |
| `tpsQuant` | quant of `tps` | 122 |
| `kv` | KV-cache bytes per token from the model's config.json (`bytesPerToken`, `slidingBytesPerToken`, `slidingWindow`, `source`, `note`) | 119 |
| `activeParams` | active parameters per token for MoE models (billions) | 77 |
| `runtimeCaveat` | runtime caveat shown with the model | 7 |
| `tpsChip` | chip of `tps` when it is not the reference chip | 4 |
| `noRuntime` | `true` = no Mac runtime yet | 2 |
| `noRuntimeReason` | why | 2 |

## Measure your Mac

[`tools/llmcheck-bench.sh`](tools/llmcheck-bench.sh) is a short, readable bash script (MIT) for Apple Silicon. It detects your chip, GPU cores, RAM and macOS version, runs **llama-bench** on a GGUF file or **mlx_lm.benchmark** on an MLX model you already have (prefill at 512 and 8,192 tokens; 128-token plain decode at the shortest context and at 8K; 3 timed runs each, medians), and prints a filled submission plus a link that fills in the issue form.

```sh
git clone https://github.com/Humanoid-Intel/llmcheck-data.git && cd llmcheck-data
tools/llmcheck-bench.sh --dry-run ~/models/Qwen3.6-35B-A3B-Q4_K_M.gguf   # shows what it would run
tools/llmcheck-bench.sh ~/models/Qwen3.6-35B-A3B-Q4_K_M.gguf             # llama.cpp (brew install llama.cpp)
tools/llmcheck-bench.sh mlx-community/<an MLX repo you have downloaded>   # mlx-lm (pip install mlx-lm)
```

It never downloads a model, uploads anything, calls a network service or sends telemetry (MLX runs with `HF_HUB_OFFLINE=1`), and its output carries no user name, path or serial number. Speculative decoding is off by construction: neither tool drafts tokens. Read it before you run it: it is 285 lines.

## Submit a benchmark

1. Open a [**Benchmark submission**](../../issues/new?template=benchmark-submission.yml) issue (or use the link the script prints).
2. Fill in the hardware, the exact model build and quant, the runtime version, the plain-decode speed and its prompt depth, and paste the raw output.
3. A maintainer reviews it; an accepted run joins the index as a `community` row credited to your GitHub handle, at the next data release.

Guidelines, including how to report a speculative-decoding figure: [CONTRIBUTING.md](CONTRIBUTING.md) and [llmcheck.net/contribute](https://llmcheck.net/contribute). No GitHub account? Email llmcheck@protonmail.com.

## License

The data is released under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/): use it for anything, including commercial work, and attribute "LLMCheck (llmcheck.net)". Community-submitted rows are contributed under the same licence. The code in `tools/` is MIT-licensed ([tools/LICENSE](tools/LICENSE)).

## How to cite

See **[llmcheck.net/cite](https://llmcheck.net/cite)** for BibTeX, APA and plain-link formats.

## Links

- Leaderboard: [llmcheck.net/leaderboard](https://llmcheck.net/leaderboard)
- Benchmarks: [llmcheck.net/benchmarks](https://llmcheck.net/benchmarks)
- Methodology: [llmcheck.net/methodology](https://llmcheck.net/methodology)
- Changelog of the site: [llmcheck.net/changelog](https://llmcheck.net/changelog)
