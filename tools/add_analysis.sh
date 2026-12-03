#!/usr/bin/env bash
# Add a report to the site: copies the PDF to reports/ and renders its front page to img/analyses/.
# Usage: tools/add_analysis.sh path/to/report.pdf file-slug
# Then add the printed entry to data/analyses.json (or add the report in Pages CMS instead of using this script).
# Uses poppler (pdftoppm/pdfinfo) when installed, otherwise macOS's built-in sips/mdls.
set -euo pipefail
pdf="$1"; slug="$2"
cd "$(dirname "$0")/.."

cp "$pdf" "reports/$slug.pdf"
if command -v pdftoppm >/dev/null; then
  pdftoppm -f 1 -l 1 -scale-to-x 1280 -scale-to-y -1 -jpeg -jpegopt quality=85 -singlefile "reports/$slug.pdf" "img/analyses/$slug"
  n=$(pdfinfo "reports/$slug.pdf" | awk '/^Pages:/{print $2}')
else
  sips -s format jpeg -s formatOptions 85 --resampleWidth 1280 "reports/$slug.pdf" --out "img/analyses/$slug.jpg" >/dev/null
  n=$(mdls -raw -name kMDItemNumberOfPages "reports/$slug.pdf" 2>/dev/null || echo "")
fi

echo "Done: reports/$slug.pdf and img/analyses/$slug.jpg (${n:-?} pages). Add to the \"reports\" list in data/analyses.json:"
cat <<EOF
    {
      "company": "...",
      "analysts": "...",
      "date": "YYYY-MM-DD",
      "pdf": "reports/$slug.pdf",
      "cover": "img/analyses/$slug.jpg",
      "pages": ${n:-0},
      "file": "$slug",
      "last": false,
      "sector": "",
      "market": "Sweden",
      "thesis": ""
    },
EOF
