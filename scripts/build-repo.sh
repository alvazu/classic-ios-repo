#!/usr/bin/env bash
set -euo pipefail

# Rebuild Cydia APT repository metadata (Packages, Packages.gz, Packages.bz2, Release)
# from all .deb files in ./debs/ and generate lightweight iOS 5 WebKit depiction pages
# for any package that doesn't already have a custom depiction HTML file.
#
# Requirements (Ubuntu / Debian / WSL2):
#   sudo apt-get install -y dpkg-dev bzip2 gzip coreutils python3

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

BASE_URL="${REPO_BASE_URL:-https://alvazu.github.io/classic-ios-repo}"
ORIGIN="${REPO_ORIGIN:-Classic iOS 5 Repo}"
LABEL="${REPO_LABEL:-Classic iOS 5}"
DESCRIPTION="${REPO_DESCRIPTION:-Open-source iOS 5.1.1 Cydia repository and legacy tweak directory by alvazu}"

for cmd in dpkg-scanpackages bzip2 gzip md5sum sha1sum sha256sum python3; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "ERROR: Missing required tool '$cmd'. Install via: sudo apt-get install -y dpkg-dev bzip2 gzip python3" >&2
        exit 1
    fi
done

mkdir -p debs depictions

echo "[1/4] Scanning ./debs with dpkg-scanpackages..."
dpkg-scanpackages -m ./debs > Packages.raw

echo "[2/4] Generating missing iOS 5 depictions and injecting Depiction URLs..."
python3 - "$BASE_URL" <<'PY'
import html
import os
import sys

base_url = sys.argv[1].rstrip("/")
raw = open("Packages.raw", "r", encoding="utf-8", errors="replace").read().strip()

blocks = [b for b in raw.split("\n\n") if b.strip()]
out_blocks = []

for block in blocks:
    lines = block.splitlines()
    fields = {}
    has_depiction = False
    for line in lines:
        if ":" in line and not line.startswith(" "):
            k, v = line.split(":", 1)
            fields[k.strip()] = v.strip()
            if k.strip().lower() == "depiction":
                has_depiction = True

    pkg = fields.get("Package", "")
    name = fields.get("Name", pkg)
    ver = fields.get("Version", "")
    author = fields.get("Author", fields.get("Maintainer", "Unknown"))
    desc = fields.get("Description", "")
    section = fields.get("Section", "Tweaks")
    depends = fields.get("Depends", "None")

    if pkg:
        dep_path = os.path.join("depictions", f"{pkg}.html")
        if not os.path.exists(dep_path):
            doc = f"""<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
<title>{html.escape(name)}</title>
<style>
body {{ margin:0; padding:10px; font-family:Helvetica, Arial, sans-serif; font-size:14px; background:#c5ccd4; color:#222; }}
.card {{ background:#fff; border:1px solid #9aa4b0; -webkit-border-radius:8px; border-radius:8px; margin-bottom:10px; overflow:hidden; }}
.card h2 {{ margin:0; padding:10px 12px; font-size:16px; background:#f2f4f7; border-bottom:1px solid #d5dbe2; }}
.row {{ padding:9px 12px; border-bottom:1px solid #e5e8ec; word-wrap:break-word; }}
.row:last-child {{ border-bottom:none; }}
.lbl {{ color:#4c566c; font-weight:bold; }}
</style>
</head>
<body>
<div class="card">
  <h2>{html.escape(name)}</h2>
  <div class="row">{html.escape(desc)}</div>
</div>
<div class="card">
  <div class="row"><span class="lbl">Package ID:</span> {html.escape(pkg)}</div>
  <div class="row"><span class="lbl">Version:</span> {html.escape(ver)}</div>
  <div class="row"><span class="lbl">Section:</span> {html.escape(section)}</div>
  <div class="row"><span class="lbl">Author:</span> {html.escape(author)}</div>
  <div class="row"><span class="lbl">Depends:</span> {html.escape(depends)}</div>
</div>
</body>
</html>
"""
            with open(dep_path, "w", encoding="utf-8") as f:
                f.write(doc)

        # Always point Depiction to our own iOS 5 WebKit-compatible depiction page
        lines = [l for l in lines if not l.lower().startswith("depiction:")]
        lines.append(f"Depiction: {base_url}/depictions/{pkg}.html")

    out_blocks.append("\n".join(lines))

with open("Packages", "w", encoding="utf-8", newline="\n") as f:
    if out_blocks:
        f.write("\n\n".join(out_blocks) + "\n\n")
    else:
        f.write("")

# Also refresh the package list in index.html between AUTO-PACKAGES markers
if os.path.exists("index.html"):
    idx = open("index.html", "r", encoding="utf-8").read()
    start_tag = "<!-- AUTO-PACKAGES-START -->"
    end_tag = "<!-- AUTO-PACKAGES-END -->"
    if start_tag in idx and end_tag in idx:
        rows = []
        seen_pkgs = {}
        for block in out_blocks:
            fmap = {}
            for line in block.splitlines():
                if ":" in line and not line.startswith(" "):
                    k, v = line.split(":", 1)
                    fmap[k.strip()] = v.strip()
            pid = fmap.get("Package", "")
            if pid:
                seen_pkgs[pid] = fmap
        for pid in sorted(seen_pkgs, key=lambda k: seen_pkgs[k].get("Name", k).lower()):
            fmap = seen_pkgs[pid]
            pname = html.escape(fmap.get("Name", pid))
            pver = html.escape(fmap.get("Version", ""))
            pdesc = html.escape(fmap.get("Description", ""))
            rows.append(
                f'    <div class="row">\n'
                f'      <strong>{pname}</strong> <span class="badge">v{pver}</span><br>\n'
                f'      <span class="muted">{pdesc}</span><br>\n'
                f'      <a href="depictions/{html.escape(pid)}.html">查看详情</a>\n'
                f'    </div>'
            )
        rendered = "\n".join(rows) if rows else '    <div class="row muted">暂无软件包。</div>'
        pre = idx.split(start_tag, 1)[0]
        post = idx.split(end_tag, 1)[1]
        new_idx = f"{pre}{start_tag}\n{rendered}\n{end_tag}{post}"
        with open("index.html", "w", encoding="utf-8", newline="\n") as f:
            f.write(new_idx)

os.remove("Packages.raw")
print(f"Indexed {len(out_blocks)} package(s).")
PY

echo "[3/4] Compressing Packages -> Packages.gz & Packages.bz2..."
gzip -9 -c Packages > Packages.gz
bzip2 -9 -c Packages > Packages.bz2

echo "[4/4] Generating Release metadata with MD5/SHA1/SHA256 checksums..."
DATE_UTC="$(LC_ALL=C date -u '+%a, %d %b %Y %H:%M:%S +0000')"

{
    echo "Origin: $ORIGIN"
    echo "Label: $LABEL"
    echo "Suite: stable"
    echo "Version: 1.0"
    echo "Codename: ios"
    echo "Architectures: iphoneos-arm"
    echo "Components: main"
    echo "Description: $DESCRIPTION"
    echo "Date: $DATE_UTC"
    echo "MD5Sum:"
    for f in Packages Packages.gz Packages.bz2; do
        printf " %s %16d %s\n" "$(md5sum "$f" | awk '{print $1}')" "$(wc -c < "$f")" "$f"
    done
    echo "SHA1:"
    for f in Packages Packages.gz Packages.bz2; do
        printf " %s %16d %s\n" "$(sha1sum "$f" | awk '{print $1}')" "$(wc -c < "$f")" "$f"
    done
    echo "SHA256:"
    for f in Packages Packages.gz Packages.bz2; do
        printf " %s %16d %s\n" "$(sha256sum "$f" | awk '{print $1}')" "$(wc -c < "$f")" "$f"
    done
} > Release

echo "=== Cydia APT repository rebuilt successfully ==="
ls -lh Packages Packages.gz Packages.bz2 Release
