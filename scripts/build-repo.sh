#!/usr/bin/env bash
set -euo pipefail

# Rebuild Cydia APT repository metadata (Packages, Packages.gz, Packages.bz2, Release)
# from all .deb files in ./debs/, generate lightweight iOS 5 WebKit depiction pages,
# and update the package list in index.html.
#
# Uses an in-memory Python ar/tar parser instead of dpkg-scanpackages so legacy iOS
# .deb archives with restrictive Unix permission bits inside control.tar.* never
# fail with "Permission denied" on modern Ubuntu runners.
#
# Requirements (Ubuntu / Debian / WSL2):
#   sudo apt-get install -y bzip2 gzip coreutils python3 zstd

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

BASE_URL="${REPO_BASE_URL:-https://alvazu.github.io/classic-ios-repo}"
ORIGIN="${REPO_ORIGIN:-Classic iOS 5 Repo}"
LABEL="${REPO_LABEL:-Classic iOS 5}"
DESCRIPTION="${REPO_DESCRIPTION:-Open-source iOS 5.1.1 Cydia repository and legacy tweak directory by alvazu}"

for cmd in bzip2 gzip md5sum sha1sum sha256sum python3; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "ERROR: Missing required tool '$cmd'." >&2
        exit 1
    fi
done

mkdir -p debs depictions

echo "[1/3] Scanning ./debs in-memory, updating depictions and index.html..."
python3 - "$BASE_URL" <<'PY'
import hashlib
import html
import io
import lzma
import os
import re
import subprocess
import sys
import tarfile
from pathlib import Path
from urllib.parse import quote

base_url = sys.argv[1].rstrip("/")
debs_dir = Path("debs")
depictions_dir = Path("depictions")
depictions_dir.mkdir(exist_ok=True)


def extract_control_from_deb(deb_path: Path) -> str:
    data = deb_path.read_bytes()
    if len(data) < 8 or data[:8] != b"!<arch>\n":
        raise ValueError("not a valid ar/.deb archive")

    pos = 8
    control_member_name = None
    control_member_bytes = None

    while pos + 60 <= len(data):
        header = data[pos : pos + 60]
        pos += 60
        raw_name = header[0:16].decode("ascii", errors="replace").strip()
        size_str = header[48:58].decode("ascii", errors="replace").strip()
        if not size_str:
            break
        size = int(size_str)
        member_data = data[pos : pos + size]
        pos += size
        if size % 2 == 1:
            pos += 1

        # Handle BSD extended filename format (#1/<len>)
        if raw_name.startswith("#1/"):
            name_len = int(raw_name[3:])
            name = member_data[:name_len].rstrip(b"\x00").decode("ascii", errors="replace")
            member_data = member_data[name_len:]
        else:
            name = raw_name.rstrip("/")

        if name.startswith("control.tar"):
            control_member_name = name
            control_member_bytes = member_data
            break

    if control_member_bytes is None:
        raise ValueError("missing control.tar.* member")

    if control_member_name.endswith(".zst"):
        proc = subprocess.run(
            ["zstd", "-dc"],
            input=control_member_bytes,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            check=True,
        )
        tar_obj = tarfile.open(fileobj=io.BytesIO(proc.stdout), mode="r:")
    elif control_member_name.endswith((".lzma", ".xz")):
        raw_tar = lzma.decompress(control_member_bytes)
        tar_obj = tarfile.open(fileobj=io.BytesIO(raw_tar), mode="r:")
    else:
        tar_obj = tarfile.open(fileobj=io.BytesIO(control_member_bytes), mode="r:*")

    with tar_obj as tf:
        for m in tf.getmembers():
            if not m.isfile():
                continue
            bn = os.path.basename(m.name.lstrip("./"))
            if bn == "control":
                f = tf.extractfile(m)
                if f is None:
                    continue
                return f.read().decode("utf-8", errors="replace")

    raise ValueError("missing control file inside control.tar")


def parse_control_fields(control_text: str):
    """Parse RFC822-style Debian control stanza preserving multiline values."""
    text = control_text.replace("\r\n", "\n").replace("\r", "\n").strip("\n")
    # Take first stanza if multiple exist
    first_stanza = text.split("\n\n", 1)[0]
    entries = []
    for line in first_stanza.splitlines():
        if not line.strip():
            continue
        if line[0] in (" ", "\t"):
            if entries:
                entries[-1][1].append(line)
        elif ":" in line:
            k, v = line.split(":", 1)
            entries.append([k.strip(), [v.strip()]])
    return entries


strip_keys = {"filename", "size", "md5sum", "sha1", "sha256", "depiction"}
records = []
skipped = []

for deb_path in sorted(debs_dir.glob("*.deb"), key=lambda p: p.name.lower()):
    try:
        ctrl_text = extract_control_from_deb(deb_path)
        entries = parse_control_fields(ctrl_text)
        fmap = {k.lower(): (k, vals) for k, vals in entries}
        pkg = fmap.get("package", ("", [""]))[1][0].strip()
        ver = fmap.get("version", ("", [""]))[1][0].strip()
        if not pkg or not ver:
            raise ValueError("missing Package or Version field")

        raw_bytes = deb_path.read_bytes()
        size = len(raw_bytes)
        md5 = hashlib.md5(raw_bytes).hexdigest()
        sha1 = hashlib.sha1(raw_bytes).hexdigest()
        sha256 = hashlib.sha256(raw_bytes).hexdigest()

        clean_entries = [(k, vals) for k, vals in entries if k.lower() not in strip_keys]
        if "architecture" not in fmap:
            clean_entries.append(("Architecture", ["iphoneos-arm"]))

        safe_pkg = re.sub(r"[^A-Za-z0-9._+-]", "_", pkg)
        dep_rel = f"depictions/{safe_pkg}.html"
        dep_path = Path(dep_rel)

        name = fmap.get("name", ("", [pkg]))[1][0].strip() or pkg
        author = (
            fmap.get("author", ("", [""]))[1][0].strip()
            or fmap.get("maintainer", ("", [""]))[1][0].strip()
            or "Unknown"
        )
        section = fmap.get("section", ("", ["Tweaks"]))[1][0].strip() or "Tweaks"
        depends = fmap.get("depends", ("", ["None"]))[1][0].strip() or "None"
        desc_vals = fmap.get("description", ("", [""]))[1]
        desc_short = desc_vals[0].strip() if desc_vals else ""

        if not dep_path.exists():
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
  <div class="row">{html.escape(desc_short)}</div>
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
            dep_path.write_text(doc, encoding="utf-8", newline="\n")

        stanza_lines = []
        for k, vals in clean_entries:
            stanza_lines.append(f"{k}: {vals[0]}")
            for cont in vals[1:]:
                stanza_lines.append(cont)
        stanza_lines.append(f"Filename: ./debs/{deb_path.name}")
        stanza_lines.append(f"Size: {size}")
        stanza_lines.append(f"MD5sum: {md5}")
        stanza_lines.append(f"SHA1: {sha1}")
        stanza_lines.append(f"SHA256: {sha256}")
        stanza_lines.append(f"Depiction: {base_url}/{quote(dep_rel)}")

        records.append({
            "pkg": pkg,
            "safe_pkg": safe_pkg,
            "name": name,
            "ver": ver,
            "desc": desc_short,
            "filename": deb_path.name,
            "stanza": "\n".join(stanza_lines),
        })
    except Exception as exc:
        print(f"WARNING: Skipping {deb_path}: {exc}", file=sys.stderr)
        skipped.append((deb_path.name, str(exc)))

records.sort(key=lambda r: (r["pkg"].lower(), r["ver"], r["filename"].lower()))

with open("Packages", "w", encoding="utf-8", newline="\n") as f:
    if records:
        f.write("\n\n".join(r["stanza"] for r in records) + "\n\n")
    else:
        f.write("")

# Refresh the package list in index.html between AUTO-PACKAGES markers
idx_path = Path("index.html")
if idx_path.exists():
    idx = idx_path.read_text(encoding="utf-8")
    start_tag = "<!-- AUTO-PACKAGES-START -->"
    end_tag = "<!-- AUTO-PACKAGES-END -->"
    if start_tag in idx and end_tag in idx:
        latest = {}
        for r in records:
            latest[r["pkg"]] = r
        rows = []
        for pid in sorted(latest, key=lambda k: latest[k]["name"].lower()):
            r = latest[pid]
            rows.append(
                f'    <div class="row">\n'
                f'      <strong>{html.escape(r["name"])}</strong> <span class="badge">v{html.escape(r["ver"])}</span><br>\n'
                f'      <span class="muted">{html.escape(r["desc"])}</span><br>\n'
                f'      <a href="depictions/{quote(r["safe_pkg"])}.html">查看详情</a>\n'
                f'    </div>'
            )
        rendered = "\n".join(rows) if rows else '    <div class="row muted">暂无软件包。</div>'
        pre = idx.split(start_tag, 1)[0]
        post = idx.split(end_tag, 1)[1]
        idx_path.write_text(f"{pre}{start_tag}\n{rendered}\n{end_tag}{post}", encoding="utf-8", newline="\n")

print(f"Indexed {len(records)} package(s) ({len(skipped)} skipped).")
PY

echo "[2/3] Compressing Packages -> Packages.gz & Packages.bz2..."
gzip -9 -c Packages > Packages.gz
bzip2 -9 -c Packages > Packages.bz2

echo "[3/3] Generating Release metadata with MD5/SHA1/SHA256 checksums..."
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
