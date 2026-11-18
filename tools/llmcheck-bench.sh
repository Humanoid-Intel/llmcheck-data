#!/usr/bin/env bash
# llmcheck-bench.sh: measure PLAIN decode speed on an Apple Silicon Mac and print a filled
# LLMCheck benchmark submission (https://llmcheck.net/contribute).
#
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 LLMCheck (llmcheck.net). Full licence text: tools/LICENSE.
#
# WHAT IT RUNS, AND NOTHING ELSE
#   a .gguf file  -> llama-bench (llama.cpp): prefill at 512 and DEPTH tokens, then
#                    128-token decode at depth 0 and at DEPTH
#   an MLX model  -> mlx_lm.benchmark (mlx-lm): 512-token prompt + 128 tokens, then a
#                    DEPTH-token prompt + 128 tokens
#   Each test runs REPS timed times after the runtime's own warm-up run; the median is
#   reported. Neither tool drafts tokens, so every figure is plain decode: speculative
#   decoding / MTP is OFF. Report a drafted speed separately, from the same sitting
#   (see https://llmcheck.net/contribute#speculative).
#
# WHAT IT NEVER DOES
#   No downloads, no uploads, no network calls, no telemetry. MLX runs with
#   HF_HUB_OFFLINE=1, so a model that is not already on disk fails instead of
#   downloading. Results stay in the output folder until you paste them yourself. The
#   submission block carries no user name, file path, serial number or host name.
#
# USAGE
#   tools/llmcheck-bench.sh [options] MODEL [-- extra arguments for the runtime]
#     MODEL is a .gguf file (llama.cpp), or an MLX model folder or an already-downloaded
#     Hugging Face repo id such as mlx-community/Qwen3.5-9B-4bit (MLX).
#   -e, --engine llama|mlx  force the runtime (default: .gguf -> llama, anything else -> mlx)
#   -r, --reps N            timed runs per test (default 3)
#   -d, --depth N           the long-context depth in tokens (default 8192)
#   -o, --out DIR           output folder (default ./llmcheck-bench-YYYYmmdd-HHMMSS)
#   -n, --dry-run           print the system details and the commands; run nothing
#   -h, --help              show this help
#
# Needs only what macOS ships (bash 3.2, awk, sed, sysctl, system_profiler, pmset) plus
# the runtime you benchmark: `brew install llama.cpp` (llama-bench) or `pip install mlx-lm`.

set -u
set -o pipefail

VERSION="1.0 (2026-11-19)"
ISSUE_URL="https://github.com/Humanoid-Intel/llmcheck-data/issues/new?template=benchmark-submission.yml"

ENGINE=""; REPS=3; DEPTH=8192; OUT=""; DRY=0; MODEL=""
EXTRA=()

die()  { printf 'llmcheck-bench: %s\n' "$*" >&2; exit 1; }
warn() { printf 'llmcheck-bench: warning: %s\n' "$*" >&2; }
usage() { sed -n '2,/^$/p' "$0" | sed 's/^# \{0,1\}//'; }

# ---------- arguments ----------
while [ $# -gt 0 ]; do
  case "$1" in
    -e|--engine|-r|--reps|-d|--depth|-o|--out)
      [ $# -ge 2 ] || die "$1 needs a value"
      case "$1" in
        -e|--engine) ENGINE="$2" ;;
        -r|--reps)   REPS="$2" ;;
        -d|--depth)  DEPTH="$2" ;;
        -o|--out)    OUT="$2" ;;
      esac
      shift 2 ;;
    -n|--dry-run) DRY=1; shift ;;
    -h|--help) usage; exit 0 ;;
    --) shift; EXTRA=("$@"); break ;;
    -*) die "unknown option: $1 (try --help)" ;;
    *) [ -z "$MODEL" ] || die "one model per run"; MODEL="$1"; shift ;;
  esac
done

[ -n "$MODEL" ] || { usage; exit 1; }
case "$REPS"  in ''|*[!0-9]*) die "--reps must be a whole number" ;; esac
case "$DEPTH" in ''|*[!0-9]*) die "--depth must be a whole number" ;; esac
[ "$REPS" -ge 1 ] || die "--reps must be at least 1"
[ "$DEPTH" -gt 512 ] || die "--depth must be more than 512"
if [ -z "$ENGINE" ]; then
  case "$MODEL" in *.gguf|*.GGUF) ENGINE=llama ;; *) ENGINE=mlx ;; esac
fi
case "$ENGINE" in llama|mlx) ;; *) die "--engine must be llama or mlx" ;; esac

# ---------- this Mac ----------
[ "$(uname -s)" = Darwin ] || die "this script is for macOS on Apple Silicon"
if [ "$(uname -m)" != arm64 ]; then
  [ "$(sysctl -n sysctl.proc_translated 2>/dev/null)" = 1 ] \
    && die "this shell runs under Rosetta; open a native (arm64) Terminal and run it again" \
    || die "this script is for Apple Silicon Macs"
fi

HW=$(system_profiler SPHardwareDataType 2>/dev/null)
hwfield() { printf '%s\n' "$HW" | awk -F': ' -v k="$1" '$1 ~ "^ *" k "$" { print $2; exit }'; }
MAC_NAME=$(hwfield "Model Name")
MAC_ID=$(hwfield "Model Identifier")
CHIP=$(hwfield "Chip")
[ -n "$CHIP" ] || CHIP=$(sysctl -n machdep.cpu.brand_string 2>/dev/null)
CPU_CORES=$(hwfield "Total Number of Cores")
RAM_GB=$(( $(sysctl -n hw.memsize) / 1073741824 ))
GPU_CORES=$(system_profiler SPDisplaysDataType 2>/dev/null | awk -F': ' '/Total Number of Cores/ { print $2; exit }')
MACOS="$(sw_vers -productVersion 2>/dev/null) ($(sw_vers -buildVersion 2>/dev/null))"
case "$(pmset -g batt 2>/dev/null | head -n 1)" in
  *"AC Power"*)      POWER="Plugged in" ;;
  *"Battery Power"*) POWER="Battery" ;;
  *)                 POWER="unknown" ;;
esac
LOWPOWER=$(pmset -g 2>/dev/null | awk '$1 == "lowpowermode" { print $2; exit }')
WIRED=$(sysctl -n iogpu.wired_limit_mb 2>/dev/null)
case "$WIRED" in ''|0) WIRED_NOTE="iogpu.wired_limit_mb default" ;; *) WIRED_NOTE="iogpu.wired_limit_mb=$WIRED" ;; esac
case "$MAC_NAME" in
  "MacBook Air"|"MacBook Pro"|"Mac mini"|"Mac Studio"|"iMac"|"Mac Pro") MAC_LINE="$MAC_NAME" ;;
  *) MAC_LINE="" ;;
esac

[ "$POWER" = Battery ] && warn "running on battery: plug in, or check System Settings > Battery: a Low Power Energy Mode on battery slows the GPU"
[ "${LOWPOWER:-0}" = 1 ] && warn "Low Power Mode is on: turn it off (System Settings > Battery)"

# ---------- helpers ----------
num() { printf '%s\n' "$2" | sed -n "s/.*\"$1\": *\([-0-9.eE+]*\).*/\1/p" | head -n 1; }
str() { printf '%s\n' "$2" | sed -n "s/.*\"$1\": *\"\([^\"]*\)\".*/\1/p" | head -n 1; }
val() { local v; v=$(num "$1" "$2"); [ -n "$v" ] || v=$(str "$1" "$2"); printf '%s' "${v:-?}"; }
median() { sort -n | awk '{ a[NR] = $1 } END { if (NR == 0) exit; if (NR % 2) printf "%.2f\n", a[(NR + 1) / 2]; else printf "%.2f\n", (a[NR / 2] + a[NR / 2 + 1]) / 2 }'; }
maxof()  { sort -n | tail -n 1; }
urlenc() {
  local s="$1" out="" c n i LC_ALL=C
  for (( i = 0; i < ${#s}; i++ )); do
    c="${s:i:1}"
    case "$c" in
      [a-zA-Z0-9.~_-]) out="$out$c" ;;
      *) n=$(printf '%d' "'$c"); [ "$n" -lt 0 ] && n=$(( n + 256 )); out="$out$(printf '%%%02X' "$n")" ;;
    esac
  done
  printf '%s' "$out"
}
show() {
  printf '  $'
  for a in "$@"; do case "$a" in *[[:space:]]*) printf " '%s'" "$a" ;; *) printf ' %s' "$a" ;; esac; done
  printf '\n'
}

MODEL_LABEL=$(basename "$MODEL")       # never the full path: it can carry your user name
PP_SHORT=""; PP_LONG=""; TG_SHORT=""; TG_LONG=""; PEAK=""
QUANT=""; RUNTIME=""; SETTINGS="$WIRED_NOTE"; DEPTH_SHORT=""

# ---------- the run ----------
if [ "$DRY" = 0 ]; then
  [ -n "$OUT" ] || OUT="./llmcheck-bench-$(date +%Y%m%d-%H%M%S)"
  mkdir -p "$OUT" || die "cannot create $OUT"
  : > "$OUT/raw-output.txt"
fi

if [ "$ENGINE" = llama ]; then
  command -v llama-bench >/dev/null 2>&1 || die "llama-bench not found: brew install llama.cpp (or build llama.cpp)"
  [ -f "$MODEL" ] || die "no such file: $MODEL (this script never downloads models)"
  CMD_PP=(llama-bench -m "$MODEL" -p "512,$DEPTH" -n 0 -r "$REPS" -o jsonl -oe md)
  CMD_TG=(llama-bench -m "$MODEL" -p 0 -n 128 -d "0,$DEPTH" -r "$REPS" -o jsonl -oe md)
  if [ "$DRY" = 1 ]; then
    echo "Would run:"; show "${CMD_PP[@]}" ${EXTRA[@]+"${EXTRA[@]}"}; show "${CMD_TG[@]}" ${EXTRA[@]+"${EXTRA[@]}"}
  else
    echo "Running llama-bench (prefill 512 + $DEPTH tokens, then decode at depth 0 + $DEPTH; $REPS runs each)."
    echo "A large model at $DEPTH tokens can take several minutes. Leave the Mac alone until it finishes."
    "${CMD_PP[@]}" ${EXTRA[@]+"${EXTRA[@]}"} > "$OUT/llama-bench-prefill.jsonl" 2> "$OUT/llama-bench-prefill.log" \
      || { tail -n 20 "$OUT/llama-bench-prefill.log" >&2; die "llama-bench failed (log: $OUT/llama-bench-prefill.log)"; }
    "${CMD_TG[@]}" ${EXTRA[@]+"${EXTRA[@]}"} > "$OUT/llama-bench-decode.jsonl" 2> "$OUT/llama-bench-decode.log" \
      || { tail -n 20 "$OUT/llama-bench-decode.log" >&2; die "llama-bench failed (log: $OUT/llama-bench-decode.log)"; }
    grep -h '^|' "$OUT/llama-bench-prefill.log" "$OUT/llama-bench-decode.log" >> "$OUT/raw-output.txt"
    LINE=""
    while IFS= read -r l; do
      case "$l" in *'"n_prompt"'*) ;; *) continue ;; esac
      LINE="$l"
      np=$(num n_prompt "$l"); ng=$(num n_gen "$l"); nd=$(num n_depth "$l")
      med=$(printf '%s\n' "$l" | sed -n 's/.*"samples_ts": *\[\([^]]*\)\].*/\1/p' | tr ',' '\n' | tr -d ' ' | grep . | median)
      [ -n "$med" ] || med=$(num avg_ts "$l")
      if   [ "$ng" = 0 ] && [ "$np" = 512 ];      then PP_SHORT="$med"
      elif [ "$ng" = 0 ] && [ "$np" = "$DEPTH" ]; then PP_LONG="$med"
      elif [ "$ng" != 0 ] && [ "$nd" = 0 ];       then TG_SHORT="$med"
      elif [ "$ng" != 0 ] && [ "$nd" = "$DEPTH" ]; then TG_LONG="$med"
      fi
    done < <(cat "$OUT/llama-bench-prefill.jsonl" "$OUT/llama-bench-decode.jsonl")
    [ -n "$LINE" ] || die "llama-bench printed no results (logs in $OUT)"
    MTYPE=$(str model_type "$LINE"); BACKENDS=$(str backends "$LINE")
    BPW=$(awk -v s="$(num model_size "$LINE")" -v p="$(num model_n_params "$LINE")" 'BEGIN { if (p > 0) printf "%.2f", s * 8 / p }')
    FQ=$(printf '%s\n' "$MODEL_LABEL" | grep -Eio '(UD-)?(IQ[1-4]_[A-Z0-9_]+|Q[2-8]_[A-Z0-9_]+|TQ[12]_0|BF16|F16|F32|MXFP4|NVFP4)' | tail -n 1 | tr '[:lower:]' '[:upper:]')
    QUANT="${FQ:-unstated} (from the file name; llama.cpp reports \"$MTYPE\", ${BPW:-?} bits per weight)"
    RUNTIME="llama.cpp build b$(num build_number "$LINE") ($(str build_commit "$LINE")), llama-bench, backend ${BACKENDS:-?}"
    SETTINGS="$SETTINGS; flash attention $(val flash_attn "$LINE") (-1 = auto); KV cache $(val type_k "$LINE")/$(val type_v "$LINE")"
    DEPTH_SHORT="0 tokens (128 tokens generated from an empty context)"
  fi
else
  command -v mlx_lm.benchmark >/dev/null 2>&1 || die "mlx_lm.benchmark not found: pip install mlx-lm"
  CACHE="${HF_HUB_CACHE:-${HF_HOME:-$HOME/.cache/huggingface}/hub}"
  if [ -d "$MODEL" ]; then
    CFG="$MODEL/config.json"
  else
    SNAP="$CACHE/models--${MODEL//\//--}/snapshots"
    [ -d "$SNAP" ] || die "$MODEL is not on disk (looked in $CACHE). This script never downloads: fetch the model yourself first, then run it again."
    CFG=$(ls -d "$SNAP"/*/config.json 2>/dev/null | head -n 1)
  fi
  BITS=""; GS=""
  if [ -n "${CFG:-}" ] && [ -f "$CFG" ]; then
    BITS=$(grep -Eo '"bits": *[0-9]+' "$CFG" | head -n 1 | grep -Eo '[0-9]+$')
    GS=$(grep -Eo '"group_size": *[0-9]+' "$CFG" | head -n 1 | grep -Eo '[0-9]+$')
  fi
  if [ -n "$BITS" ]; then QUANT="MLX ${BITS}-bit${GS:+ (group size $GS)} (from config.json)"
  else QUANT="unstated (no quantization block in config.json: unquantized, or check the model card)"; fi
  EXE=$(command -v mlx_lm.benchmark); SB=$(head -n 1 "$EXE"); SB=${SB#\#!}
  case "$SB" in *"env "*) set -- $SB; shift; PY="$1" ;; *) PY="$SB" ;; esac
  VERS=$("$PY" -c 'from importlib.metadata import version as v; print("mlx-lm %s, mlx %s" % (v("mlx-lm"), v("mlx")))' 2>/dev/null)
  RUNTIME="${VERS:-mlx-lm (version unknown: add it by hand)}, mlx_lm.benchmark"
  CMD_S=(mlx_lm.benchmark --model "$MODEL" -p 512 -g 128 -n "$REPS")
  CMD_L=(mlx_lm.benchmark --model "$MODEL" -p "$DEPTH" -g 128 -n "$REPS")
  if [ "$DRY" = 1 ]; then
    echo "Would run (with HF_HUB_OFFLINE=1):"; show "${CMD_S[@]}" ${EXTRA[@]+"${EXTRA[@]}"}; show "${CMD_L[@]}" ${EXTRA[@]+"${EXTRA[@]}"}
  else
    echo "Running mlx_lm.benchmark (512-token prompt, then $DEPTH tokens; 128 generated; $REPS runs each)."
    echo "A large model at $DEPTH tokens can take several minutes. Leave the Mac alone until it finishes."
    HF_HUB_OFFLINE=1 "${CMD_S[@]}" ${EXTRA[@]+"${EXTRA[@]}"} > "$OUT/mlx-short.log" 2>&1 \
      || { tail -n 20 "$OUT/mlx-short.log" >&2; die "mlx_lm.benchmark failed (log: $OUT/mlx-short.log)"; }
    HF_HUB_OFFLINE=1 "${CMD_L[@]}" ${EXTRA[@]+"${EXTRA[@]}"} > "$OUT/mlx-long.log" 2>&1 \
      || { tail -n 20 "$OUT/mlx-long.log" >&2; die "mlx_lm.benchmark failed (log: $OUT/mlx-long.log)"; }
    grep -h -E '^(Timing|Trial|Averages)' "$OUT/mlx-short.log" "$OUT/mlx-long.log" >> "$OUT/raw-output.txt"
    trial() { grep -h '^Trial' "$1" | sed -n "s/.*$2=\([0-9.]*\).*/\1/p"; }
    PP_SHORT=$(trial "$OUT/mlx-short.log" prompt_tps | median)
    TG_SHORT=$(trial "$OUT/mlx-short.log" generation_tps | median)
    PP_LONG=$(trial "$OUT/mlx-long.log" prompt_tps | median)
    TG_LONG=$(trial "$OUT/mlx-long.log" generation_tps | median)
    PEAK=$( { trial "$OUT/mlx-short.log" peak_memory; trial "$OUT/mlx-long.log" peak_memory; } | maxof)
    [ -n "$TG_SHORT" ] || die "mlx_lm.benchmark printed no results (logs in $OUT)"
    DEPTH_SHORT="512 tokens (a 512-token prompt, then 128 tokens generated)"
  fi
fi

KDEPTH="$(( DEPTH / 1024 ))K"; [ $(( DEPTH % 1024 )) = 0 ] || KDEPTH="$DEPTH tokens"

if [ "$DRY" = 1 ]; then
  printf '\nThis Mac: %s (%s), %s, %s GPU cores, %s GB, macOS %s, %s\n' \
    "${MAC_NAME:-?}" "${MAC_ID:-?}" "${CHIP:-?}" "${GPU_CORES:-?}" "$RAM_GB" "$MACOS" "$POWER"
  echo "Dry run: nothing was run and no files were written."
  exit 0
fi

# ---------- the submission ----------
SUB="$OUT/submission.md"
{
  echo "### LLMCheck benchmark submission (llmcheck-bench.sh $VERSION)"
  echo
  echo "Mac model: ${MAC_NAME:-?} (${MAC_ID:-?})"
  echo "Chip: ${CHIP:-?}; CPU cores: ${CPU_CORES:-?}"
  echo "GPU cores: ${GPU_CORES:-?}"
  echo "Unified memory (GB): $RAM_GB"
  echo "macOS version: $MACOS"
  echo "Power source: $POWER (Low Power Mode: $( [ "${LOWPOWER:-0}" = 1 ] && echo on || echo off ))"
  echo "Model: $MODEL_LABEL"
  echo "Quantization: $QUANT"
  echo "Runtime + version: $RUNTIME"
  echo "Plain decode tok/s: ${TG_SHORT:-?}"
  echo "Prompt depth of that figure: $DEPTH_SHORT"
  echo "Plain decode at deeper context: $KDEPTH: ${TG_LONG:-?}"
  echo "Prefill tok/s: 512 tokens: ${PP_SHORT:-?}; $DEPTH tokens: ${PP_LONG:-?}"
  echo "Speculative decoding: off (the benchmark tool never drafts tokens)"
  echo "Peak memory (GB): ${PEAK:-not reported by this tool}"
  echo "Runs: $REPS timed runs per test after the tool's warm-up run; every figure is the median"
  echo "Settings: $SETTINGS"
  echo
  echo "Raw output:"
  echo '```text'
  cat "$OUT/raw-output.txt"
  echo '```'
} > "$SUB"

Q="&title=$(urlenc "[Benchmark] ${CHIP#Apple } ${RAM_GB} GB, $MODEL_LABEL")"
Q="$Q&chip=$(urlenc "${CHIP:-}")&gpu-cores=$(urlenc "${GPU_CORES:-}")&ram=$RAM_GB&macos=$(urlenc "$MACOS")"
Q="$Q&model=$(urlenc "$MODEL_LABEL")&quant=$(urlenc "$QUANT")&runtime=$(urlenc "$RUNTIME")"
Q="$Q&toks=$(urlenc "${TG_SHORT:-}")&depth=$(urlenc "$DEPTH_SHORT")&ctx-tps=$(urlenc "$KDEPTH: ${TG_LONG:-}")"
Q="$Q&prefill=$(urlenc "512 tokens: ${PP_SHORT:-}; $DEPTH tokens: ${PP_LONG:-}")&peak-memory=$(urlenc "${PEAK:-}")"
Q="$Q&repeats=$(urlenc "$REPS timed runs per test after the tool's warm-up; medians (llmcheck-bench.sh $VERSION)")"

cat "$SUB"
echo
echo "Saved: $SUB (and the raw logs in $OUT/)"
echo
echo "To submit, open this link: it fills in the form's text fields (nothing is sent until you press Submit)."
echo "Then pick Mac model${MAC_LINE:+ ($MAC_LINE)}, Power source ($POWER) and, for speculative decoding, \"No: it was off\","
echo "and paste $OUT/raw-output.txt into 'Raw output' (pbcopy < \"$OUT/raw-output.txt\" copies it)."
echo
echo "$ISSUE_URL$Q"
echo
echo "No GitHub account? Email submission.md to llmcheck@protonmail.com."
