# Check release environment drift

Use this recipe before a release when a production-like environment file should
be reviewed against a base file.

## Run the demo

```bash
bash demo/run-release-env-check.sh
```

The demo compares `fixtures/env-base.env` with
`fixtures/env-missing.prod.env`. Drift is expected, so the script checks that the
CLI exits with code `1` for the Markdown, JSON, and JSON Patch-style reports.

## Review the artifacts

The script writes files under `.tmp/demo-release-env-check/`:

- `prod-drift.md` for a pull request or release issue;
- `prod-drift.json` for automation that needs structured severity data;
- `prod-drift.patch.json` for JSON Patch-style follow-up;
- `release-review.md` as a compact release reviewer summary.

## Why this is safe to copy

The fixture files are committed examples, and the script only reads local files
and writes temporary artifacts. It does not contact an environment, deploy a
change, or claim that a value is correct for production.
