# Contributing to LLMCheck Data

## How a benchmark gets into the index

1. **Submit** via the [Benchmark submission issue form](../../issues/new?template=benchmark-submission.yml). The verbose output paste is required — it's how numbers get verified.
2. **Review.** A maintainer checks the paste against the claimed tok/s, sanity-checks it against the estimation model for that chip/model/quant (a result far outside the expected band gets a follow-up question, not an automatic rejection), and confirms the hardware/runtime details are complete.
3. **Merge.** Accepted results are added to `benchmarks.json`/`benchmarks.csv` as `community` provenance rows and published to llmcheck.net on the next data release. The issue is closed with a link to the row.

Turnaround is best-effort — this is a solo-maintained index.

## Quality guidelines

Results are most useful when the run conditions are clean:

- **Plugged in**, not on battery (Apple Silicon throttles on battery).
- **Other apps closed** — browsers and Electron apps eat unified memory and skew results.
- **Exact versions noted**: runtime (e.g. Ollama 0.9.3), macOS version, model file/quant (e.g. Q4_K_M).
- **Eval rate, not prompt processing** — report the generation tok/s.
- Prefer the **second or third run** (first run includes model load / cache warmup).
- If you can, note the **context length** used; long contexts materially change throughput.

Submissions that can't be verified from the paste, or that omit the runtime/quant, will get a request for more info before merging.

## Provenance and credit

Every row in the dataset is labeled `estimated`, `sourced`, or `community`. Community rows carry the submitter's GitHub handle in the source field, and the merged data is published under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) — by submitting, you agree to contribute your result under that license.

## Everything else

Data corrections, methodology arguments, or anything non-benchmark: [llmcheck.net/contribute](https://llmcheck.net/contribute).
