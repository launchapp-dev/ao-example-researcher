#!/usr/bin/env bash
# format-output.sh — Post-report formatting script
# Generates citation index from sources.json and confirms report output
# Run from the project root (examples/researcher/)

set -e

echo "=== Researcher: Format Output ==="

# --- Locate the latest report ---
LATEST=$(ls -t reports/report-*.md 2>/dev/null | head -1)
if [ -z "$LATEST" ]; then
  echo "ERROR: No report found in reports/ — run the write-report phase first"
  exit 1
fi

echo "Latest report: $LATEST"
WORD_COUNT=$(wc -w < "$LATEST")
echo "Word count: $WORD_COUNT"

# --- Copy to latest.md for easy access ---
cp "$LATEST" reports/latest.md
echo "Copied to: reports/latest.md"

# --- Generate citation index if sources.json exists ---
if [ -f data/sources.json ]; then
  echo "Generating citation index..."
  node -e "
    const fs = require('fs');
    const data = JSON.parse(fs.readFileSync('data/sources.json', 'utf8'));
    const sources = data.sources || [];
    const index = sources
      .sort((a, b) => (b.relevance_score || 0) - (a.relevance_score || 0))
      .map(s => ({
        key: s.id,
        title: s.title,
        author: s.author,
        date: s.date,
        url: s.url,
        type: s.type,
        relevance: s.relevance_score,
        sub_question_id: s.sub_question_id,
        key_claims_count: (s.key_claims || []).length
      }));
    const output = {
      generated_at: new Date().toISOString(),
      report_file: process.argv[1],
      total_sources: sources.length,
      by_type: sources.reduce((acc, s) => {
        acc[s.type] = (acc[s.type] || 0) + 1;
        return acc;
      }, {}),
      sources: index
    };
    fs.writeFileSync('reports/citation-index.json', JSON.stringify(output, null, 2));
    console.log('Citation index written: reports/citation-index.json (' + sources.length + ' sources)');
  " "$LATEST" 2>/dev/null || echo "Skipped citation index (Node.js not available)"
fi

echo ""
echo "=== Output Summary ==="
echo "  Report:         $LATEST"
echo "  Latest link:    reports/latest.md"
if [ -f reports/citation-index.json ]; then
  echo "  Citation index: reports/citation-index.json"
fi
echo ""
echo "Done."
