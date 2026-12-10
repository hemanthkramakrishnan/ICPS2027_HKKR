# Re-sampling plan (fixed 2026-11-25, before any re-sampling request)

**Why.** OpenAI and Anthropic rejected `temperature: 0` for `gpt-6-astra` and `claude-opus-5-5`, so each of
their 90 programs in the corpus is one random draw. DeepSeek and Qwen ran at temperature 0 and are not re-sampled.
This study measures how much the verification verdicts depend on that draw.

**Design.**
- Models: `gpt`, `claude` exactly as in `models.json` (frozen 2026-10-14). No other model is added or substituted.
  If a model version is no longer served, that is reported; no replacement is used.
- All 15 specifications × 3 regimes, as in the corpus (no specification is selected).
- Draws 2, 3 and 4: three new independent requests per cell. The original corpus is draw 1.
  Total: 2 models × 15 × 3 × 3 = **270 requests**.
- Same prompt, system prompt, settings, extraction and transport-retry rules as the corpus (`generate.py`).
  Outputs go to `generated_draws/<model>/<regime>_d<N>/`; the corpus and its results are not touched.
- Each program is compiled with MATIEC and verified in ML, LOGIX (32-bit) and UNO (16-bit), exactly as the corpus.

**Outcomes, fixed now.**
1. *Verdict stability*: for each model × specification × regime cell and each configuration, whether the
   verdict (SAFE / UNSAFE / no compiling code) is the same in all four draws. Reported as the share of
   stable cells, per model and configuration.
2. *Pass-rate spread*: per model and configuration, the pass count in each of the four draws (min–max).
3. *New target-dependent failures*: any re-sampled program that is SAFE at one target width and UNSAFE at the other.
   These, and only these, are run on hardware (the Uno and one 32-bit platform), with the same test-vector rules.

**Reporting rule.** All results are reported, whatever they show, in the paper and the final report.
Draw 1 stays the primary corpus; draws 2–4 are a robustness analysis.

**How to run (on the PC with the API keys).** From `plc-hw-gap/generation/`, in two terminals at once:

```
python generate.py --models gpt --draw 2
python generate.py --models claude --draw 2
```

then the same with `--draw 3` and `--draw 4`. A run is resumable: rerun the same command after any error.
Commit and push `generated_draws/` when all three draws are done.
