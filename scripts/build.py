#!/usr/bin/env python3
"""Validate the plugin and build the distributable bundle.

Usage:
  python3 scripts/build.py          # validate, then write dist/*.plugin
  python3 scripts/build.py --check  # validate only

Output (deterministic, so unchanged content gives byte-identical files):
  dist/<name>-<version>.plugin   versioned bundle
  dist/<name>.plugin             stable-name copy (used by README links)
Requires: python3 and PyYAML (pip install pyyaml).
"""
import hashlib, json, os, re, subprocess, sys, zipfile
from pathlib import Path

try:
    import yaml
except ImportError:
    sys.exit("PyYAML is required: pip install pyyaml")

ROOT = Path(__file__).resolve().parent.parent
EXCLUDE_TOP = {".git", ".github", "dist", "scripts", "node_modules"}
EXCLUDE_NAMES = {".DS_Store", "Thumbs.db", ".gitignore"}
errors = []


def err(msg):
    errors.append(msg)


def frontmatter(path):
    m = re.match(r"^---\n(.*?)\n---\n", path.read_text(encoding="utf-8"), re.S)
    if not m:
        return None, "missing frontmatter"
    try:
        data = yaml.safe_load(m.group(1))
    except Exception as e:
        return None, f"invalid YAML: {str(e).splitlines()[0]}"
    return (data, None) if isinstance(data, dict) else (None, "frontmatter is not a mapping")


# ---- manifest ----
try:
    manifest = json.loads((ROOT / ".claude-plugin/plugin.json").read_text())
except Exception as e:
    sys.exit(f"ERROR: cannot read .claude-plugin/plugin.json: {e}")
name, version = manifest.get("name", ""), manifest.get("version", "")
if not re.fullmatch(r"[a-z0-9]+(-[a-z0-9]+)*", name):
    err(f"plugin name must be kebab-case: {name!r}")
if not re.fullmatch(r"\d+\.\d+\.\d+", version):
    err(f"version must be semver MAJOR.MINOR.PATCH: {version!r}")

# ---- changelog must mention this version ----
cl = ROOT / "CHANGELOG.md"
if not cl.exists():
    err("CHANGELOG.md is missing")
elif not re.search(rf"^## v?{re.escape(version)}\b", cl.read_text(), re.M):
    err(f"CHANGELOG.md has no '## {version}' heading (bump the changelog when you bump the version)")
if not (ROOT / "LICENSE").exists():
    err("LICENSE is missing")

# ---- marketplace file ----
mp = ROOT / ".claude-plugin/marketplace.json"
if mp.exists():
    try:
        names = [p.get("name") for p in json.loads(mp.read_text()).get("plugins", [])]
        if name not in names:
            err(f"marketplace.json does not list plugin {name!r}")
    except Exception as e:
        err(f"marketplace.json invalid: {e}")

# ---- agents and skills ----
agents = sorted((ROOT / "agents").glob("*.md"))
if not agents:
    err("no agents found in agents/")
for f in agents:
    data, e = frontmatter(f)
    if e:
        err(f"{f.relative_to(ROOT)}: {e}")
        continue
    for k in ("name", "description"):
        if not data.get(k):
            err(f"{f.relative_to(ROOT)}: frontmatter missing '{k}'")
    if data.get("name") != f.stem:
        err(f"{f.relative_to(ROOT)}: name {data.get('name')!r} does not match filename")
skills = sorted((ROOT / "skills").glob("*/SKILL.md"))
if not skills:
    err("no skills found in skills/")
for f in skills:
    data, e = frontmatter(f)
    if e:
        err(f"{f.relative_to(ROOT)}: {e}")
        continue
    for k in ("name", "description"):
        if not data.get(k):
            err(f"{f.relative_to(ROOT)}: frontmatter missing '{k}'")
    if data.get("name") != f.parent.name:
        err(f"{f.relative_to(ROOT)}: name {data.get('name')!r} does not match folder")

# ---- shell scripts: executable and syntactically valid ----
for sh in sorted(ROOT.glob("skills/**/*.sh")):
    if not os.access(sh, os.X_OK):
        err(f"{sh.relative_to(ROOT)}: not executable (chmod +x)")
    r = subprocess.run(["bash", "-n", str(sh)], capture_output=True, text=True)
    if r.returncode:
        err(f"{sh.relative_to(ROOT)}: bash syntax error: {r.stderr.strip()}")

if errors:
    print("Validation failed:", file=sys.stderr)
    for m in errors:
        print(f"  - {m}", file=sys.stderr)
    sys.exit(1)
print(f"Validated {name} {version}: {len(agents)} agents, {len(skills)} skills")
if "--check" in sys.argv:
    sys.exit(0)

# ---- bundle (deterministic) ----
files = []
for p in sorted(ROOT.rglob("*")):
    rel = p.relative_to(ROOT)
    if not p.is_file() or rel.parts[0] in EXCLUDE_TOP or p.name in EXCLUDE_NAMES:
        continue
    files.append(rel)

dist = ROOT / "dist"
dist.mkdir(exist_ok=True)
versioned, stable = dist / f"{name}-{version}.plugin", dist / f"{name}.plugin"
for old in dist.glob("*.plugin"):  # remove bundles from other versions
    if old not in (versioned, stable):
        try:
            old.unlink()
        except OSError as e:
            print(f"warning: could not remove stale {old.name}: {e}", file=sys.stderr)
with zipfile.ZipFile(versioned, "w", zipfile.ZIP_DEFLATED) as z:
    for rel in files:
        info = zipfile.ZipInfo(rel.as_posix(), date_time=(1980, 1, 1, 0, 0, 0))
        info.compress_type = zipfile.ZIP_DEFLATED
        info.create_system = 3
        mode = 0o755 if os.access(ROOT / rel, os.X_OK) else 0o644
        info.external_attr = (0o100000 | mode) << 16
        z.writestr(info, (ROOT / rel).read_bytes())
stable.write_bytes(versioned.read_bytes())
sha = hashlib.sha256(versioned.read_bytes()).hexdigest()[:12]
print(f"Built {versioned.relative_to(ROOT)} and {stable.relative_to(ROOT)} ({len(files)} files, sha256 {sha})")
