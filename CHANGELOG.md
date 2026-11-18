# Changelog

Dataset syncs, newest first. The site's own changelog: [llmcheck.net/changelog](https://llmcheck.net/changelog).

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
