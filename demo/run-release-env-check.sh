#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$ROOT/.tmp/demo-release-env-check"

rm -rf "$OUT"
mkdir -p "$OUT"

cd "$ROOT"
npm run build

set +e
node dist/cli.js fixtures/env-base.env fixtures/env-missing.prod.env \
  --format markdown > "$OUT/prod-drift.md"
markdown_status=$?
node dist/cli.js fixtures/env-base.env fixtures/env-missing.prod.env \
  --format json > "$OUT/prod-drift.json"
json_status=$?
node dist/cli.js fixtures/env-base.env fixtures/env-missing.prod.env \
  --json-patch > "$OUT/prod-drift.patch.json"
patch_status=$?
set -e

test "$markdown_status" -eq 1
test "$json_status" -eq 1
test "$patch_status" -eq 1

node - "$OUT/prod-drift.json" > "$OUT/release-review.md" <<'NODE'
const fs = require("node:fs");
const report = JSON.parse(fs.readFileSync(process.argv[2], "utf8"));
const items = Array.isArray(report) ? report : report.differences ?? report.results ?? [];
const sample = items.slice(0, 6).map((item) => {
  const key = item.key ?? item.path ?? item.name ?? "unknown";
  const severity = item.severity ?? "review";
  const type = item.type ?? item.kind ?? "drift";
  return `- ${key}: ${type} (${severity})`;
});

console.log("# Release Environment Drift Review");
console.log("");
console.log("Base fixture: `fixtures/env-base.env`");
console.log("Compare fixture: `fixtures/env-missing.prod.env`");
console.log("");
console.log("## Review Items");
console.log("");
console.log(sample.length ? sample.join("\n") : "- Drift detected; inspect `prod-drift.json` for details.");
console.log("");
console.log("## Artifacts");
console.log("");
console.log("- `prod-drift.md` for pull request review");
console.log("- `prod-drift.json` for automation");
console.log("- `prod-drift.patch.json` for JSON Patch-style follow-up");
NODE

grep -q "Release Environment Drift Review" "$OUT/release-review.md"
grep -q "fixtures/env-missing.prod.env" "$OUT/prod-drift.md"
grep -q "op" "$OUT/prod-drift.patch.json"

echo "Release env drift artifacts written to $OUT"
echo "  $OUT/prod-drift.md"
echo "  $OUT/prod-drift.json"
echo "  $OUT/prod-drift.patch.json"
echo "  $OUT/release-review.md"
