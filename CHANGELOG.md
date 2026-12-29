# Changelog

Dataset syncs, newest first. The site's own changelog: [llmcheck.net/changelog](https://llmcheck.net/changelog).

## Data 2026-12-29 (released 29 December 2026)

Replaces the 28 December 2026 files. Every file is as published on llmcheck.net.

**Read this first**
- **Many more published runs.** 349 community rows were posted on omlx.ai and read through the [run list by raytone-lab](https://github.com/raytone-lab/awesome-local-inference-recipes) (MIT). Their notes say so. [How we chose them](https://llmcheck.net/methodology#run-list).
- **Three estimates were far too low** on the M5 Max: Mistral Small 4 (now 88 tok/s), GLM-4.5-Air (50) and Laguna S 2.1 (69, still an estimate).
- **Lookup table on the SSD.** Qwen4-35B-A3B runs on Macs with 24 to 36 GB carry `ssdStreamed: true`. Leave them out when you compare chips.
- **Three rows credit the person who ran the test** instead of a blog that quoted it: DeepSeek V4 Flash on the M5 Max and M3 Max (ds4 README) and GLM 5.2 on the M3 Ultra (oMLX pull request 1984). GLM 5.2 moves from 14.5 to 15.6 tok/s: the old figure came from a 32K-token prompt.
- **Eight runs from the [Local AI Registry](https://github.com/sybil-solutions/local-ai-registry)** (MIT), the first with LFM3-1.7B on the M5 Max and Qwen 3.5 9B on the M3.

**Catalog** (143 → 143 models).

**Benchmarks** (802 → 1250 rows).
- Now: 74 sourced, 870 community and 306 estimated rows; 944 measured rows cover 104 models on 20 chips. Every row carries its provenance and, if measured, its source URL.

**Macs** (103 → 103 configurations).
- By condition: 44 refurb, 30 discontinued, 29 current.

**Repository**
- New files: `CITATION.cff`, `.zenodo.json`.
- The previous files remain in this repository's git history (last commit before this sync: 9b8739f, 28 Dec 2026).

## 28 December 2026: benchmark form removed

- This repository no longer takes benchmark submissions. The form, `CONTRIBUTING.md` and the script in `tools/` are gone. LLMCheck collects runs that are already published and links each one.
- No row changed. The one run sent in here ([#1](https://github.com/Humanoid-Intel/llmcheck-data/issues/1)) stays in the data.
- Mistakes can still be reported with the data correction form.

## Data 2026-12-28 (released 28 December 2026)

Replaces the 18 November 2026 files. Every file is as published on llmcheck.net.

**Read this first**
- **Used-Mac prices corrected.** Two in three of the 29 used prices in `macs.json` were more than 15% off, most of the high-memory ones far too low. They are now typical US sale prices with a range, a source and a check date.
- **Estimates refitted.** Small mixture-of-experts estimates for M1, M2 and M3 chips were too high and fell by up to about a third ([methodology](https://llmcheck.net/methodology#refit-december)). Measured rows are unchanged.
- **GLM 5.2 corrected.** Its capability score had leaned on a SWE-bench Pro figure we could not trace to a source.
- All corrections to the index: [llmcheck.net/corrections](https://llmcheck.net/corrections).

**Catalog** (130 → 143 models).
- 18 added: Muse Glimmer 1.5 30B, Nanbeige4.3-3B, Nemotron-Labs Cascade-3, Amazon Ergo, Ternary Bonsai 2.5 27B, Ling-3.2-flash, Ling-3.3-flash, Mistral 5 Nano Preview, Mistral 5 Flash Preview, Raon-1 mini, Ling-3.2-air, ERNIE 5.5 Flash Preview, Inkling 2 Mini, Hy4.1 flash, Hy4, Qwen4-35B-A3B, Aion 1.0 Instruct 2.3B, GLM-5.4.
- 5 from the old file are gone:
  - KAT-Coder-V2.5, Bonsai 27B, Hermes 4 70B, Ternary Bonsai 2 27B, Nemotron 3.5 Bolt E4B: removed, or replaced by a newer version (reasons in the [site changelog](https://llmcheck.net/changelog)).

**Benchmarks** (620 → 802 rows).
- Now: 74 sourced, 422 community and 306 estimated rows; 496 measured rows cover 77 models on 19 chips. Every row carries its provenance and, if measured, its source URL.
- New model fields: `capEvidence` (34), `fileChecked` (134), `fileGB` (134), `fileSrc` (134), `loops` (4), `minRamSrc` (10), `ngramSSD` (2), `totalNote` (6), `totalParams` (138) (see README > Fields).
- New Mac fields: `priceChecked` (73), `priceConfidence` (73), `priceRange` (73), `priceSales` (73), `priceSource` (73) (see README > Fields).

**Macs** (54 → 103 configurations).
- By condition: 44 refurb, 30 discontinued, 29 current.

**Repository**
- New files: `LICENSE`, `.github/ISSUE_TEMPLATE/data-correction.yml`.
- The previous files remain in this repository's git history (last commit before this sync: 4e573a6, 18 Nov 2026).

## Data 2026-11-18 (released 19 November 2026)

First sync since the 11 July 2026 files, which no longer matched llmcheck.net. Every file is now as published on the site.

**Catalog** (79 → 130 models).
28 entries from the old file are gone:
- **19 removed in the August 2026 audit, because no primary source supports them** (no Hugging Face model card or lab announcement; they should never have been published): Qwen 4, Qwen 4.1 32B-A3B, Qwen 4 Coder, Qwen 4 4B, Qwen 4 Preview 32B-A3B, Llama 5 405B, Llama 5 70B, Llama 5 8B, Llama 5 Scout, Phi-5 Large 28B, Phi-5 Medium 14B, Phi-5 Mini, Gemma 4.5 27B, Gemma 4.5 12B, DeepSeek R3, Mistral Medium 4, Mistral Voyage Pro 70B, Command R+ 2, Grok 4 Open. Their benchmark rows are removed too.
- **9 renamed** to the real model each entry described: GLM 5.2 Air → GLM-4.5-Air; DeepSeek R2 → DeepSeek V3.2-Speciale; Mistral Voyage 24B → Mistral Small 3.2 24B; Qwen 3.5 → Qwen 3.5 397B-A17B; Step-3.5 Flash → Step-3.5-Flash; Nemotron Cascade 2 → Nemotron-Cascade 2; Qwen3-Coder-Next 80B-A3B → Qwen3-Coder-Next; Qwen 3.5 35B → Qwen 3.5 35B-A3B; Ministral 14B → Ministral 3 14B.

**Benchmarks** (227 → 620 rows).
- The 16 'M4 Ultra' rows are gone: Apple never made that chip.
- The old file labelled all 227 rows `estimated`; its CSV had no provenance column.
- Now: 73 sourced, 247 community and 300 estimated rows; 320 measured rows cover 61 models on 18 chips. Every row carries its provenance and, if measured, its source URL.
- New optional row fields: `ctxTps` (165 rows), `prefillTps` (193 rows), `spec` (16 rows) (see README > Fields).
- New optional model field: `kv`, KV-cache bytes per token from config.json (119 models).
- Community submissions from this repository merged: [#1](https://github.com/Humanoid-Intel/llmcheck-data/issues/1).

**Macs** (26 → 54 configurations).
- The fictional configurations are gone: mac-studio-m4-ultra-96gb, mac-studio-m4-ultra-192gb.
- Memory bandwidth is per configuration (a binned part carries its own, lower figure); every configuration has a condition (current, refurb, discontinued or upcoming), and current ones carry Apple's list price with the date it was checked.

**Repository**
- New `data/v1/`: the stable July 2026 field set, filled from the current data.
- New `tools/llmcheck-bench.sh` (MIT): a plain-decode + prefill benchmark for contributors, no network calls.
- The submission form now asks for GPU cores, the exact model build, the quant, the prompt depth of each figure, deeper-context and prefill speeds, and a separate same-sitting figure with speculative decoding on.
- The README no longer says LLMCheck might mark a row as its own measurement: LLMCheck runs no benchmarks of its own.
- The previous files remain in this repository's git history (last commit before this sync: bcf7e70, 9 Jul 2026).

## Data 2026-07-11 (first publication, commit bcf7e70, 9 July 2026)

The first upload of the catalog, benchmark and Mac files. Superseded and corrected by the entry above.
