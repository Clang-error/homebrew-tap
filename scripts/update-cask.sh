#!/bin/bash
# Syncs Casks/clangnotch.rb with a stable release of Clang-error/clangnotch.
#   update-cask.sh [VERSION] [--push]
# VERSION (e.g. 2.1.0) picks that release, which must be the latest; without it, the latest.
# --push commits, audits, and pushes after updating.
set -euo pipefail

want="" push=0
for arg in "$@"; do
    case "$arg" in
        --push) push=1 ;;
        *) want="${arg#v}" ;;
    esac
done

cd "$(dirname "$0")/.."
cask="Casks/clangnotch.rb"
repo="Clang-error/clangnotch"

release_json=$(gh release view --repo "$repo" --json tagName,assets)
latest_tag=$(python3 -c 'import json, sys; print(json.load(sys.stdin)["tagName"].lstrip("v"))' <<<"$release_json")
if [ -n "$want" ] && [ "$want" != "$latest_tag" ]; then
    echo "v$want is not the latest stable release (latest: v$latest_tag)." >&2
    exit 1
fi
latest_version=$(python3 -c '
import json, sys
data = json.loads(sys.stdin.read())
tag = data["tagName"].lstrip("v")
assets = data.get("assets", [])
dmg = next((a for a in assets if a.get("name") == "ClangNotch.dmg"), None)
if not dmg:
    sys.exit("ClangNotch.dmg not found on latest release " + data["tagName"])
digest = dmg.get("digest") or ""
sha = digest.split("sha256:")[-1] if digest.startswith("sha256:") else ""
print(tag)
print(sha)
' <<<"$release_json" | { IFS= read -r v; IFS= read -r s; echo "$v|$s"; })

version="${latest_version%%|*}"
sha="${latest_version#*|}"

if [ -z "$sha" ]; then
    tmp_dmg=$(mktemp -t clangnotch-dmg)
    trap 'rm -f "$tmp_dmg"' EXIT
    curl -fsSL "https://github.com/$repo/releases/download/v${version}/ClangNotch.dmg" -o "$tmp_dmg"
    sha=$(shasum -a 256 "$tmp_dmg" | awk '{print $1}')
fi

current_version=$(sed -n 's/^  version "\(.*\)"/\1/p' "$cask" | head -1)
current_sha=$(sed -n 's/^  sha256 "\(.*\)"/\1/p' "$cask" | head -1)

if [ "$current_version" = "$version" ] && [ "$current_sha" = "$sha" ]; then
    echo "Already up to date at $version ($sha)."
    exit 0
fi

python3 - "$cask" "$version" "$sha" <<'PY'
import pathlib, re, sys
path = pathlib.Path(sys.argv[1])
version, sha = sys.argv[2], sys.argv[3]
text = path.read_text()
text = re.sub(r'^  version ".*"$', f'  version "{version}"', text, count=1, flags=re.M)
text = re.sub(r'^  sha256 ".*"$', f'  sha256 "{sha}"', text, count=1, flags=re.M)
path.write_text(text)
PY

echo "Updated $cask: $current_version -> $version ($sha)"
git diff -- "$cask"

if [ "$push" = 1 ]; then
    ruby -c "$cask" >/dev/null
    git add "$cask"
    git commit -m "Update clangnotch to $version"
    git push origin main
    taps=$(brew tap)
    if [[ "$taps" == *"clang-error/tap"* ]]; then
        brew update >/dev/null
        brew audit --cask --strict --online clang-error/tap/clangnotch
    fi
fi
