# LLMCheck Data

**Open dataset of local-LLM speed on Apple Silicon Macs: the model catalog, every benchmark row with its provenance, and the Mac configurations behind [llmcheck.net](https://llmcheck.net).**

![license](https://img.shields.io/badge/license-CC%20BY%204.0-lightgrey.svg) ![data version](https://img.shields.io/badge/data%20version-2026--12--28-blue.svg) ![models](https://img.shields.io/badge/models-143-blue.svg) ![benchmark rows](https://img.shields.io/badge/benchmark%20rows-802-blue.svg)

Data version **2026-12-28** (published on llmcheck.net on 28 December 2026). The canonical copies live at [llmcheck.net/data](https://llmcheck.net/data/) and are updated first; this repository is synced after each data release. The `version` field inside each JSON file is the dataset date. What changed: [CHANGELOG.md](CHANGELOG.md).

## What is in it

| | |
|---|---|
| Catalog | 143 open-weight models, each traceable to a primary source (a Hugging Face model card or the lab's own announcement) |
| Benchmark rows | 802 rows for 136 models on 19 Apple chips, across 12 runtimes |
| Measured | 496 rows (74 sourced + 422 community) covering 77 models |
| Estimated | 306 rows from the published formula ([methodology](https://llmcheck.net/methodology#estimation)) |
| Mac configurations | 103 |

## Provenance

LLMCheck is an index, not a lab: it runs no benchmarks of its own. Every row carries one of three labels. The policy, as it ships inside `benchmarks.json`:

> Each row carries provenance: 'sourced' (a published figure from an accountable source — a vendor's model card or announcement, or an independent press review that documents its setup — source URL attached), 'community' (one person's run: a blog post, forum thread or benchmark submission — source URL attached), or 'estimated' (derived from the LLMCheck estimation model — memory-bandwidth scaling + quantization math; see https://llmcheck.net/methodology#estimation). No figure is claimed as first-party measured.

Three rules follow from it:

- A quant the source did not state is recorded as `unstated`, never guessed.
- One sitting (one Mac, one runtime build, one checkpoint) is one row, entered at its shortest context ([methodology](https://llmcheck.net/methodology#sessions)).
- Speculative-decoding speeds (MTP heads, draft models) are a different workload and are never entered as plain-decode rows. Where a source gives both, the drafted figure sits in the row's `spec` field (30 rows) and is never used for rankings, scores or estimates.

One source stands out: 190 of the 496 measured rows come from [omlx.ai](https://omlx.ai/), the public board of the oMLX runtime. Each row links to its run.

How the leaderboard picks the one figure it quotes for each model, and how estimates are computed: [llmcheck.net/methodology](https://llmcheck.net/methodology).

## Files

| File | Contents |
|---|---|
| [`data/models.json`](data/models.json) | The catalog: 143 open-weight models with LLMCheck Score components, minimum unified memory, licence, tags, and the speed the leaderboard quotes with its provenance. |
| [`data/benchmarks.json`](data/benchmarks.json) | 802 model × chip × quant speed rows, each with provenance and source; the estimation methodology and provenance policy ship inside the file. |
| [`data/benchmarks.csv`](data/benchmarks.csv) | The same 802 rows as CSV (24 columns, provenance and source included). |
| [`data/macs.json`](data/macs.json) | 103 Mac configurations: chip, RAM, per-configuration memory bandwidth, condition, and a US price with its check date (Apple's list price, or a typical used price for older Macs). |
| [`data/v1/`](data/v1) | `benchmarks.json`, `models.json`: the July 2026 field set (stable schema), filled from the current data. The main files may gain fields; these will not. |
| [`tools/llmcheck-bench.sh`](tools/llmcheck-bench.sh) | Contributor benchmark script (MIT): plain decode + prefill on your Mac, prints a filled submission. |
| [`CHANGELOG.md`](CHANGELOG.md) | What changed in each sync. |

## Fields

`data/benchmarks.json` rows (the last column counts the rows that carry each field):

| Field | Meaning | Rows |
|---|---|---|
| `chip` | Apple chip | 802 |
| `date` | when the figure was published or estimated | 802 |
| `model` | model name, as in models.json | 802 |
| `params` | parameter count as published | 802 |
| `provenance` | `sourced`, `community` or `estimated` | 802 |
| `quant` | quantization as the source names it (`unstated` when it did not say) | 802 |
| `tps` | plain-decode tokens per second | 802 |
| `ram` | unified memory of the Mac in GB (null when the source did not say) | 770 |
| `engine` | runtime | 496 |
| `source` | URL of the source (null for estimates) | 496 |
| `note` | free-text note (setup details, caveats) | 489 |
| `context` | prompt context of the run, as the source describes it | 407 |
| `prefillCtx` | prompt depth of `prefillTps`, e.g. `8k` | 302 |
| `prefillTps` | prompt-processing tok/s (same session) | 302 |
| `ctxTps` | plain-decode tok/s at deeper prompt depths, keyed `4k`, `8k`, `16k`, `32k`, `64k`, `128k` (same session as `tps`) | 218 |
| `ttft` | time to first token in seconds (measured rows only; estimates carry none) | 195 |
| `anchor` | `false` = displayed, but never used for estimates or rankings (unreleased code, custom loader or engine, stalled, approximate or anonymous run) | 97 |
| `bpw` | bits per weight the source states; beats the quant label when costing the row | 56 |
| `spec` | same-session speculative-decoding figure `{tps, method, workload}`; never used for rankings, scores or estimates | 30 |
| `ssdStreamed` | `true` = weights streamed from SSD; displayed, never an anchor | 9 |
| `binned` | `true` = a configuration with less memory bandwidth than the full chip, such as the 36 GB M5 Max or the 16 GB M6; never an anchor | 6 |

`data/models.json` models:

| Field | Meaning | Models |
|---|---|---|
| `capScore` | capability component of the LLMCheck Score (0-50) | 143 |
| `company` | lab | 143 |
| `context` | maximum context (thousands of tokens) | 143 |
| `desc` | one-line description | 143 |
| `dl` | download / runtime link | 143 |
| `hf` | Hugging Face link | 143 |
| `id` | stable identifier | 143 |
| `isMoE` | mixture-of-experts model | 143 |
| `license` | licence name | 143 |
| `minRam` | minimum unified memory in GB (weights + ~2 GB runtime) | 143 |
| `name` | display name | 143 |
| `params` | total parameters (billions) | 143 |
| `size` | size label | 143 |
| `tags` | use-case tags | 143 |
| `totalParams` | see the methodology page | 138 |
| `tps` | the speed the leaderboard quotes (reference-row rule) | 136 |
| `tpsProvenance` | provenance of `tps` | 136 |
| `tpsQuant` | quant of `tps` | 136 |
| `fileChecked` | see the methodology page | 134 |
| `fileGB` | see the methodology page | 134 |
| `fileSrc` | see the methodology page | 134 |
| `kv` | KV-cache bytes per token from the model's config.json (`bytesPerToken`, `slidingBytesPerToken`, `slidingWindow`, `source`, `note`) | 131 |
| `activeParams` | active parameters per token for MoE models (billions) | 90 |
| `capEvidence` | see the methodology page | 34 |
| `runtimeCaveat` | runtime caveat shown with the model | 12 |
| `minRamSrc` | see the methodology page | 10 |
| `totalNote` | see the methodology page | 6 |
| `loops` | how many times the model runs its layers per token (looped transformers only; may be a fraction) | 4 |
| `tpsChip` | chip of `tps` when it is not the reference chip | 3 |
| `ngramSSD` | see the methodology page | 2 |
| `noRuntime` | `true` = no Mac runtime yet | 2 |
| `noRuntimeReason` | why | 2 |

`data/macs.json` configurations:

| Field | Meaning | Macs |
|---|---|---|
| `amazonQuery` | search term of the site's Amazon link | 103 |
| `bandwidth` | memory bandwidth of this configuration in GB/s | 103 |
| `bestLlmPage` | the Mac's page on llmcheck.net | 103 |
| `chip` | Apple chip | 103 |
| `condition` | `current` (Apple sells it), `discontinued` (no longer sold new), `refurb` (older, used or refurbished only) or `upcoming` | 103 |
| `id` | stable identifier | 103 |
| `line` | product line | 103 |
| `priceNote` | what the price is and when it was checked | 103 |
| `ram` | unified memory in GB | 103 |
| `priceUsd` | US price: Apple's list price for current Macs, a typical past used price for the others; null when there is no sourced figure | 102 |
| `renewedQuery` | search term of the site's Amazon Renewed link | 101 |
| `priceChecked` | date the used price was checked | 73 |
| `priceConfidence` | `high` or `medium`, by number and type of sales | 73 |
| `priceRange` | low and high of the used price | 73 |
| `priceSales` | number of sales or listings behind the used price | 73 |
| `priceSource` | URL of the used price | 73 |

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
3. The run is checked against its raw output and the chip's memory bandwidth. An accepted run becomes a `community` row that links to your issue, in a later data release.

Guidelines, including how to report a speculative-decoding figure: [CONTRIBUTING.md](CONTRIBUTING.md) and [llmcheck.net/contribute](https://llmcheck.net/contribute). No GitHub account? Email llmcheck@protonmail.com.

## Report a mistake

Open a [**Data correction**](../../issues/new?template=data-correction.yml) issue or email llmcheck@protonmail.com, with the row or field that is wrong and a link that shows the right value. Corrections made so far: [llmcheck.net/corrections](https://llmcheck.net/corrections). Copies made from this repository before 18 November 2026, or from the site before 18 October 2026, contain models that were never released and rows for an "M4 Ultra", a chip Apple never made: please replace them.

## License

The data is released under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) (full text: [LICENSE](LICENSE)): use it for anything, including commercial work, and attribute "LLMCheck (llmcheck.net)". Community-submitted rows are contributed under the same licence. The code in `tools/` is MIT-licensed ([tools/LICENSE](tools/LICENSE)).

## How to cite

LLMCheck. (2026). *Local LLM index for Apple Silicon* (Version 2026-12-28) [Data set]. https://llmcheck.net/data/

BibTeX and quotable statistics: [llmcheck.net/cite](https://llmcheck.net/cite).

## Links

- Leaderboard: [llmcheck.net/leaderboard](https://llmcheck.net/leaderboard)
- Benchmarks: [llmcheck.net/benchmarks](https://llmcheck.net/benchmarks)
- Methodology: [llmcheck.net/methodology](https://llmcheck.net/methodology)
- Changelog of the site: [llmcheck.net/changelog](https://llmcheck.net/changelog)
- Corrections: [llmcheck.net/corrections](https://llmcheck.net/corrections)
