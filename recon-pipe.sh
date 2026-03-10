#!/usr/bin/env bash

# recon-pipe.sh - Fast Bug Bounty Recon Pipeline Wrapper
# Usage: ./recon-pipe.sh example.com
#        ./recon-pipe.sh '*.example.com' --light
#
# Features:
#   - Organizes output per target
#   - Subdomain enum (subfinder + assetfinder)
#   - Live host probing (httpx)
#   - Quick URL/JS collection (gau)
#   - Flags: --light (skip heavy tools), --help

set -euo pipefail

DOMAIN="${1:-}"
MODE="${2:-full}"

if [[ -z "$DOMAIN" || "$DOMAIN" == "--help" || "$DOMAIN" == "-h" ]]; then
    echo "Usage: $0 <domain> [--light]"
    echo "  Example: $0 example.com"
    echo "           $0 bugcrowd.com --light"
    exit 1
fi

# Sanitize domain for folder name (replace * and . with -)
SANITIZED=$(echo "$DOMAIN" | sed 's/[.*]/-/g' | sed 's/^-\+//;s/-\+$//')
TARGET_DIR="./targets/${SANITIZED}"

mkdir -p "$TARGET_DIR/logs"

cd "$TARGET_DIR" || exit 1

echo "[*] Starting recon for: $DOMAIN"
echo "[*] Output directory: $TARGET_DIR"
echo ""

# ────────────────────────────────────────────────
# 1. Subdomain Enumeration
# ────────────────────────────────────────────────
echo "[+] Enumerating subdomains..."

if command -v subfinder &>/dev/null; then
    subfinder -d "$DOMAIN" -silent -all | sort -u | anew subdomains.txt
else
    echo "  [!] subfinder not found — skipping"
fi

if [[ "$MODE" != "--light" ]] && command -v assetfinder &>/dev/null; then
    assetfinder --subs-only "$DOMAIN" | anew subdomains.txt
fi

# Optional: amass if you want deeper (slower)
# amass enum -passive -d "$DOMAIN" -o amass.txt && cat amass.txt | anew subdomains.txt

sort -u subdomains.txt -o unique-subs.txt
echo "    → Found $(wc -l < unique-subs.txt) unique subdomains"

# ────────────────────────────────────────────────
# 2. Probe Live Hosts
# ────────────────────────────────────────────────
echo "[+] Probing alive hosts..."

cat unique-subs.txt | httpx -silent -status-code -title -tech-detect -follow-redirects \
    -o alive.txt -csv -threads 50 2>/dev/null

echo "    → $(grep -c '^http' alive.txt || echo 0) live hosts found"

# Extract techs to CSV for easy grep/sort
if [[ -s alive.txt ]]; then
    grep -v '^http' alive.txt | cut -d',' -f1,3,4,5 > techs.csv  # url,code,title,techs
    echo "    → Techs saved to techs.csv"
fi

# ────────────────────────────────────────────────
# 3. Collect URLs / JS endpoints
# ────────────────────────────────────────────────
echo "[+] Collecting URLs & JS files..."

if command -v gau &>/dev/null; then
    cat unique-subs.txt | gau --subs --blacklist png,jpg,gif,css,woff,woff2,svg | sort -u | anew urls.txt
elif command -v waybackurls &>/dev/null; then
    cat unique-subs.txt | waybackurls | sort -u | anew urls.txt
fi

# Extract JS files
grep '\.js$' urls.txt | sort -u > js-files.txt
echo "    → $(wc -l < urls.txt) URLs collected"
echo "    → $(wc -l < js-files.txt) JS files found"

# ────────────────────────────────────────────────
# Summary
# ────────────────────────────────────────────────
echo ""
echo "====================================="
echo "          Recon Complete!"
echo "====================================="
echo "Live hosts:     $(grep -c '^http' alive.txt || echo 0)"
echo "Unique subs:    $(wc -l < unique-subs.txt)"
echo "URLs:           $(wc -l < urls.txt)"
echo "JS files:       $(wc -l < js-files.txt)"
echo ""
echo "Next steps:"
echo "  cd $TARGET_DIR"
echo "  cat alive.txt | grep '200' | grep -i 'admin'    # quick wins"
echo "  nuclei -l alive.txt -t cves/ -severity critical,high"
echo ""
echo "Happy hunting! 🚀"
