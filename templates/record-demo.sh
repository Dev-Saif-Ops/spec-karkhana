#!/usr/bin/env bash
# Records the end-to-end demo and saves it to docs/demo/.
# Run from the version folder (v1, v2 or v3) with the app up (docker compose up -d). It seeds the demo data itself.
set -euo pipefail

if ! curl -sf -o /dev/null http://localhost:3000; then
  echo "App is not running on http://localhost:3000. Run: docker compose up -d && bun run seed" >&2
  exit 1
fi

echo "Loading demo data (bun run seed)"
bun run seed

rm -rf test-results/demo
# e2e/demo.spec.ts can check process.env.KARKHANA_DEMO to add pauses only while recording.
KARKHANA_DEMO=1 bunx playwright test --config playwright.demo.config.ts

video=$(find test-results/demo -name '*.webm' -print -quit)
if [ -z "$video" ]; then
  echo "No video produced. Check e2e/demo.spec.ts and the Playwright output above." >&2
  exit 1
fi

mkdir -p docs/demo
stamp=$(date +%Y-%m-%d-%H%M)
out="docs/demo/end-to-end-$stamp"

if command -v ffmpeg >/dev/null; then
  ffmpeg -loglevel error -y -i "$video" -c:v libx264 -pix_fmt yuv420p -movflags +faststart "$out.mp4"
  echo "Saved $out.mp4"
else
  cp "$video" "$out.webm"
  echo "ffmpeg not found, saved $out.webm"
fi
