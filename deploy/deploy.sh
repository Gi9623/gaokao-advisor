#!/usr/bin/env bash
# Validate the Agent Skill package and publish it on the Aliyun ECS host.
set -euo pipefail

if [ "$(id -u)" != "0" ]; then
  # GitHub Actions runner runs as the unprivileged "gha" user; re-exec as root.
  exec sudo -n bash "$0" "$@"
fi

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP_ROOT=/opt/gaokao-advisor
PUB_ROOT=/opt/gaokao-advisor-public

cd "$REPO_ROOT"
echo "=== [gaokao-advisor] validating skill package $(date -Is) ==="
python3 -m unittest discover -s tests -v

echo "=== [gaokao-advisor] deploying files $(date -Is) ==="
rm -rf "$APP_ROOT.new"
mkdir -p "$APP_ROOT.new"
tar --exclude=.git --exclude=tests -cf - . | tar -xf - -C "$APP_ROOT.new"
rm -rf "$APP_ROOT"
mv "$APP_ROOT.new" "$APP_ROOT"

rm -rf "$PUB_ROOT"
mkdir -p "$PUB_ROOT"
cp -a "$APP_ROOT/." "$PUB_ROOT/"
cp -f site/index.html "$PUB_ROOT/index.html"
python3 - "$PUB_ROOT" <<'PY'
import pathlib
import sys
import zipfile

root = pathlib.Path(sys.argv[1])
out = root / "gaokao-advisor.zip"
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as zf:
    for p in sorted(root.rglob("*")):
        if not p.is_file() or p == out or p.name.endswith(".pyc"):
            continue
        zf.write(p, pathlib.Path("gaokao-advisor") / p.relative_to(root))
PY

echo "=== [gaokao-advisor] smoke tests $(date -Is) ==="
curl -fsS http://127.0.0.1/gaokao-advisor/ | grep -q '高考志愿填报智能顾问'
curl -fsS http://127.0.0.1/gaokao-advisor/SKILL.md | grep -q 'name: gaokao-advisor'
curl -fsS http://127.0.0.1/gaokao-advisor/config.json | python3 -m json.tool >/dev/null
test -s "$PUB_ROOT/gaokao-advisor.zip"
echo "=== [gaokao-advisor] validation, deployment and smoke tests passed $(date -Is) ==="
