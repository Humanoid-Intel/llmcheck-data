# LLMCheck Data

**Open dataset of local-LLM speed on Apple Silicon Macs: the model catalog, every benchmark row with its provenance, and the Mac configurations behind [llmcheck.net](https://llmcheck.net).**

![license](https://img.shields.io/badge/license-CC%20BY%204.0-lightgrey.svg) ![data version](https://img.shields.io/badge/data%20version-2026--12--29-blue.svg) ![models](https://img.shields.io/badge/models-143-blue.svg) ![benchmark rows](https://img.shields.io/badge/benchmark%20rows-1250-blue.svg) [![DOI](https://img.shields.io/badge/DOI-10.5281%2Fzenodo.25770909-blue.svg)](https://doi.org/10.5281/zenodo.25770909)

Data version **2026-12-29** (published on llmcheck.net on 29 December 2026). The canonical copies live at [llmcheck.net/data](https://llmcheck.net/data/) and are updated first; this repository is synced after each data release. The `version` field inside each JSON file is the dataset date. What changed: [CHANGELOG.md](CHANGELOG.md).

## What is in it

| | |
|---|---|
| Catalog | 143 open-weight models, each traceable to a primary source (a Hugging Face model card or the lab's own announcement) |
| Benchmark rows | 1250 rows for 136 models on 20 Apple chips, across 12 runtimes |
| Measured | 944 rows (74 sourced + 870 community) covering 104 models |
| Estimated | 306 rows from the published formula ([methodology](https://llmcheck.net/methodology#estimation)) |
| Mac configurations | 103 |

## Provenance

LLMCheck is an index, not a lab: it runs no benchmarks of its own. Every row carries one of three labels. The policy, as it ships inside `benchmarks.json`:

> Each row carries provenance: 'sourced' (a published figure from an accountable source — a vendor's model card or announcement, or an independent press review that documents its setup — source URL attached), 'community' (one person's run, posted in public: a blog, a forum or a benchmark board — source URL attached), or 'estimated' (derived from the LLMCheck estimation model — memory-bandwidth scaling + quantization math; see https://llmcheck.net/methodology#estimation). No figure is claimed as first-party measured.

Three rules follow from it:

- A quant the source did not state is recorded as `unstated`, never guessed.
- One sitting (one Mac, one runtime build, one checkpoint) is one row, entered at its shortest context ([methodology](https://llmcheck.net/methodology#sessions)).
- Speculative-decoding speeds (MTP heads, draft models) are a different workload and are never entered as plain-decode rows. Where a source gives both, the drafted figure sits in the row's `spec` field (30 rows) and is never used for rankings, scores or estimates.

One source stands out: 554 of the 944 measured rows come from [omlx.ai](https://omlx.ai/), the public board of the oMLX runtime. Each row links to its run.

How the leaderboard picks the one figure it quotes for each model, and how estimates are computed: [llmcheck.net/methodology](https://llmcheck.net/methodology).

## Files

| File | Contents |
|---|---|
| [`data/models.json`](data/models.json) | The catalog: 143 open-weight models with LLMCheck Score components, minimum unified memory, licence, tags, and the speed the leaderboard quotes with its provenance. |
| [`data/benchmarks.json`](data/benchmarks.json) | 1250 model × chip × quant speed rows, each with provenance and source; the estimation methodology and provenance policy ship inside the file. |
| [`data/benchmarks.csv`](data/benchmarks.csv) | The same 1250 rows as CSV (24 columns, provenance and source included). |
| [`data/macs.json`](data/macs.json) | 103 Mac configurations: chip, RAM, per-configuration memory bandwidth, condition, and a US price with its check date (Apple's list price, or a typical used price for older Macs). |
| [`data/v1/`](data/v1) | `benchmarks.json`, `models.json`: the July 2026 field set (stable schema), filled from the current data. The main files may gain fields; these will not. |
| [`CHANGELOG.md`](CHANGELOG.md) | What changed in each sync. |

## Fields

`data/benchmarks.json` rows (the last column counts the rows that carry each field):

| Field | Meaning | Rows |
|---|---|---|
| `chip` | Apple chip | 1250 |
| `date` | when the figure was published or estimated | 1250 |
| `model` | model name, as in models.json | 1250 |
| `params` | parameter count as published | 1250 |
| `provenance` | `sourced`, `community` or `estimated` | 1250 |
| `quant` | quantization as the source names it (`unstated` when it did not say) | 1250 |
| `tps` | plain-decode tokens per second | 1250 |
| `ram` | unified memory of the Mac in GB (null when the source did not say) | 1218 |
| `engine` | runtime | 944 |
| `source` | URL of the source (null for estimates) | 944 |
| `note` | free-text note (setup details, caveats) | 938 |
| `context` | prompt context of the run, as the source describes it | 853 |
| `prefillCtx` | prompt depth of `prefillTps`, e.g. `8k` | 694 |
| `prefillTps` | prompt-processing tok/s (same session) | 694 |
| `ctxTps` | plain-decode tok/s at deeper prompt depths, keyed `4k`, `8k`, `16k`, `32k`, `64k`, `128k` (same session as `tps`) | 261 |
| `ttft` | time to first token in seconds (measured rows only; estimates carry none) | 237 |
| `anchor` | `false` = displayed, but never used for estimates or rankings (unreleased code, custom loader or engine, stalled, approximate or anonymous run) | 108 |
| `bpw` | bits per weight the source states; beats the quant label when costing the row | 58 |
| `binned` | `true` = a configuration with less memory bandwidth than the full chip, such as the 36 GB M5 Max or the 16 GB M6; never an anchor | 30 |
| `spec` | same-session speculative-decoding figure `{tps, method, workload}`; never used for rankings, scores or estimates | 30 |
| `ssdStreamed` | `true` = weights streamed from SSD; displayed, never an anchor | 27 |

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

## Report a mistake

Open a [**Data correction**](../../issues/new?template=data-correction.yml) issue or email hello@llmcheck.net, with the row or field that is wrong and a link that shows the right value. Corrections made so far: [llmcheck.net/corrections](https://llmcheck.net/corrections). Copies made from this repository before 18 November 2026, or from the site before 18 October 2026, contain models that were never released and rows for an "M4 Ultra", a chip Apple never made: please replace them.

## License

The data is released under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) (full text: [LICENSE](LICENSE)): use it for anything, including commercial work, and credit it. The line to copy:

```markdown
Source: [LLMCheck](https://llmcheck.net/data/), Local LLM index for Apple Silicon, version 2026-12-29
```

LLMCheck collects published runs and adds estimates; it runs no tests itself. So write "according to the LLMCheck index", not "LLMCheck measured".

## How to cite

LLMCheck. (2026). *Local LLM index for Apple Silicon* (Version 2026-12-29) [Data set]. https://doi.org/10.5281/zenodo.25770909 (current data: https://llmcheck.net/data/)

BibTeX and quotable statistics: [llmcheck.net/cite](https://llmcheck.net/cite).

## Links

- Leaderboard: [llmcheck.net/leaderboard](https://llmcheck.net/leaderboard)
- Benchmarks: [llmcheck.net/benchmarks](https://llmcheck.net/benchmarks)
- Methodology: [llmcheck.net/methodology](https://llmcheck.net/methodology)
- Changelog of the site: [llmcheck.net/changelog](https://llmcheck.net/changelog)
- Corrections: [llmcheck.net/corrections](https://llmcheck.net/corrections)
