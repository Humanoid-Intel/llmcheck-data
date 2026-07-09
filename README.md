# LLMCheck Data

**Open dataset of local-LLM performance on Apple Silicon.**

[![License: CC BY 4.0](https://img.shields.io/badge/license-CC%20BY%204.0-lightgrey.svg)](https://creativecommons.org/licenses/by/4.0/)
[![Data version](https://img.shields.io/badge/data%20version-2026--07--11-39FF14.svg)](https://llmcheck.net/data/)
[![Models](https://img.shields.io/badge/models-79-blue.svg)](https://llmcheck.net/leaderboard)
[![Benchmark rows](https://img.shields.io/badge/benchmark%20rows-227-blue.svg)](https://llmcheck.net/benchmarks)

This repository mirrors the datasets published at **[llmcheck.net/data](https://llmcheck.net/data/)** — a catalog of open-weight LLMs scored for Apple Silicon Macs (capability, speed, RAM requirements, license openness) plus per-chip throughput figures.

## What this is (and isn't)

LLMCheck is an **index, not a lab**. Every performance figure carries one of three provenance labels:

| Provenance | Meaning |
|---|---|
| `estimated` | Derived from a transparent formula (model size, quantization, memory bandwidth of the chip). See the [estimation methodology](https://llmcheck.net/methodology#estimation). |
| `sourced` | Taken from a published third-party benchmark, with a link to the original source. |
| `community` | Submitted by a user via this repo's issue form and reviewed before merging. |

We never claim to have measured a number ourselves unless a row is explicitly marked as such. If a figure has no source link, it is an estimate — treat it accordingly.

## Files

| File | Contents |
|---|---|
| [`models.json`](https://llmcheck.net/data/models.json) | The scored model catalog (79 models): LLMCheck Score components, RAM tier, license, tags. |
| [`benchmarks.json`](https://llmcheck.net/data/benchmarks.json) | 227 model × chip × quant throughput rows (tok/s), with provenance. |
| [`benchmarks.csv`](https://llmcheck.net/data/benchmarks.csv) | Same rows as CSV for spreadsheets / pandas. |

The canonical copies live at `llmcheck.net/data/` and are updated first; this repo is synced after each site release. The `version` field inside each JSON file is the dataset date.

## Submit a benchmark

Ran a model on your Mac? Contribute the numbers:

1. Open a [**Benchmark submission**](../../issues/new?template=benchmark-submission.yml) issue.
2. Fill in the form — hardware, model + quant, runtime version, tok/s, and a paste of the verbose output.
3. A maintainer reviews it and, if it passes the quality bar, merges it into the index as a `community` row credited to your GitHub handle.

Guidelines are in [CONTRIBUTING.md](CONTRIBUTING.md). Short version: plugged in, other apps closed, note your exact runtime version.

## License

All data is released under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Use it for anything, including commercial work — just attribute "LLMCheck (llmcheck.net)". Community-submitted rows are contributed under the same license.

## How to cite

See **[llmcheck.net/cite](https://llmcheck.net/cite)** for citation formats (BibTeX, APA, plain link).

## Links

- Site: [llmcheck.net](https://llmcheck.net)
- Leaderboard: [llmcheck.net/leaderboard](https://llmcheck.net/leaderboard)
- Benchmarks: [llmcheck.net/benchmarks](https://llmcheck.net/benchmarks)
- Methodology (scoring formula + estimation model): [llmcheck.net/methodology](https://llmcheck.net/methodology)
