# Release Env Drift Social Pack

## Core angle

`configdiff` gives release reviewers a local way to compare environment-shaped
files before a deploy: Markdown for humans, JSON for automation, and JSON
Patch-style output for follow-up.

## Short posts

1. A release checklist usually asks "did prod drift from the expected config?"
   `configdiff` makes that review copy-pasteable for `.env`, JSON, YAML, and
   INI-style files.

2. New demo: `bash demo/run-release-env-check.sh` compares
   `fixtures/env-base.env` against `fixtures/env-missing.prod.env` and writes a
   reviewer summary plus Markdown, JSON, and JSON Patch-style artifacts.

3. Drift exits non-zero by design. In the release demo, exit code `1` means
   differences were found and written to local review files; exit code `2` is
   reserved for invalid input or parse failures.

## Recording outline

- Show the two committed env fixtures.
- Run `bash demo/run-release-env-check.sh`.
- Open `.tmp/demo-release-env-check/release-review.md`.
- Show `prod-drift.md` for a PR comment.
- Show `prod-drift.patch.json` as automation-friendly follow-up.

## Grounding notes

- Demo command: `bash demo/run-release-env-check.sh`
- Base fixture: `fixtures/env-base.env`
- Compare fixture: `fixtures/env-missing.prod.env`
- Output directory: `.tmp/demo-release-env-check/`
- Limitation: the tool compares file content; it does not validate live
  environment correctness.
