#!/bin/sh
# Builds the nine theme files (.xpi) and the all-in-one zip into dist/.
#
# Each theme is themes/<name>/manifest.json plus a stylesheet assembled here:
# src/theme.css, with src/mono.css appended for the Mono themes (and
# src/mono-extreme.css after it for the Mono Extreme themes). The theme
# name and version in the stylesheet header come from the manifest.
#
# Needs: sh, sed, zip. Run from anywhere:
#   ./build.sh                 themes update themselves from this fork's
#                              GitHub releases
#   ./build.sh update=false    no update_url: Thunderbird never replaces them
#
# Environment (optional; the release workflow sets both):
#   PATCH         third part of the version. The manifests hold
#                 <major>.<minor> (2.0); a build makes it
#                 <major>.<minor>.<PATCH> (2.0.3). The release workflow
#                 counts releases per minor version from 1 (2.0.1, 2.0.2,
#                 ...), so every release is newer than the last and
#                 Thunderbird updates. Without it the patch is 0, older than
#                 any release, so the next update check replaces a local
#                 build with the latest release.
#   RELEASE_BASE  base URL of the GitHub releases. Default:
#                 https://github.com/bdietermann/thunderbird-clean-themes/releases
#                 The built manifests get
#                 update_url = $RELEASE_BASE/latest/download/updates.json
#                 and dist/updates.json points each theme at
#                 $RELEASE_BASE/download/v<version>/<key>-<version>.xpi.
set -eu
cd "$(dirname "$0")"

# Reads a top-level string field from a manifest. Tolerates any indentation
# and Windows line endings.
field() { sed -n "s/^[[:space:]]*\"$1\":[[:space:]]*\"\([^\"]*\)\".*/\1/p" "$2" | head -n 1; }

version=$(field version themes/clean-light/manifest.json)
[ -n "$version" ] || { echo "No version in themes/clean-light/manifest.json" >&2; exit 1; }
case "$version" in
  *[!0-9.]*|.*|*.|*..*|*.*.*|"${version%.*}") echo "Manifest version must be <major>.<minor> (e.g. \"2.0\"), not $version." >&2; exit 1 ;;
esac
base_version=$version
patch=${PATCH:-0}
case "$patch" in
  ''|*[!0-9]*) echo "PATCH must be a number, not $patch." >&2; exit 1 ;;
esac
version="$base_version.$patch"
update=true
for arg in "$@"; do
  case "$arg" in
    update=true|update=false) update=${arg#update=} ;;
    *) echo "Unknown argument: $arg (use update=false to build without updates)" >&2; exit 1 ;;
  esac
done
release_base=${RELEASE_BASE:-https://github.com/bdietermann/thunderbird-clean-themes/releases}
release_base=${release_base%/}
[ "$update" = true ] || release_base=
# Escapes a value for the replacement side of sed s|...|...|.
sed_esc() { printf '%s' "$1" | sed 's/[|&\\]/\\&/g'; }

rm -rf dist
mkdir -p dist/work

for dir in themes/*/; do
  key=$(basename "$dir")
  manifest="${dir}manifest.json"
  name=$(field name "$manifest")
  v=$(field version "$manifest")
  id=$(field id "$manifest")
  # A missing name would still build, but give a broken stylesheet header;
  # a missing id leaves the theme without a fixed identity in Thunderbird.
  [ -n "$name" ] && [ -n "$id" ] || { echo "$manifest needs a name and an id." >&2; exit 1; }
  if [ "$v" != "$base_version" ]; then
    echo "$key is version $v, but clean-light is $base_version. Update all manifests together." >&2
    exit 1
  fi

  work="dist/work/$key"
  mkdir -p "$work"
  if [ -n "$release_base" ]; then
    # update_url points at this fork's GitHub releases.
    sed "s|\\(\"update_url\"[[:space:]]*:[[:space:]]*\"\\)[^\"]*\"|\\1$(sed_esc "$release_base")/latest/download/updates.json\"|" \
        "$manifest" > "$work/manifest.json"
    grep -q "\"update_url\": *\"$release_base/" "$work/manifest.json" || {
      echo "$manifest: update_url could not be set." >&2
      exit 1
    }
  else
    # update=false: the built manifest has no update_url, so Thunderbird
    # never replaces the theme. When update_url is the last entry in its
    # block, the comma before it goes too, so the JSON stays valid.
    awk '
      /"update_url"[[:space:]]*:/ {
        if ($0 !~ /,[[:space:]]*\r?$/) {
          cr = (prev ~ /\r$/) ? "\r" : ""
          sub(/,[[:space:]]*\r?$/, cr, prev)
        }
        next
      }
      { if (have) print prev; prev = $0; have = 1 }
      END { if (have) print prev }
    ' "$manifest" > "$work/manifest.json"
    if grep -q '"update_url"' "$work/manifest.json"; then
      echo "$manifest: update_url could not be removed." >&2
      exit 1
    fi
  fi
  # The built version is <major>.<minor>.<patch>.
  sed -i "s|\\(\"version\"[[:space:]]*:[[:space:]]*\"\\)[^\"]*\"|\\1$version\"|" "$work/manifest.json"
  name_sed=$(printf '%s' "$name" | sed 's/[\/&]/\\&/g')
  sed "s/@NAME@/$name_sed/; s/@VERSION@/$version/" src/theme.css > "$work/theme.css"
  case "$key" in
    *mono*) cat src/mono.css >> "$work/theme.css" ;;
  esac
  case "$key" in
    *mono-extreme*) cat src/mono-extreme.css >> "$work/theme.css" ;;
  esac

  (cd "$work" && zip -qX "../../$key-$version.xpi" manifest.json theme.css)
  echo "built dist/$key-$version.xpi"
done

cp conversations/conversations-clean.css dist/
cp conversations/README.md dist/conversations-clean-README.md

bundle="clean-themes-$version"
mkdir -p "dist/work/$bundle"
cp dist/*.xpi dist/conversations-clean.css dist/conversations-clean-README.md "dist/work/$bundle/"
(cd dist/work && zip -qrX "../$bundle.zip" "$bundle")
echo "built dist/$bundle.zip"

rm -rf dist/work

# updates.json for Thunderbird's update check (used from the GitHub release).
if [ -n "$release_base" ]; then
  {
    printf '{\n  "addons": {\n'
    sep=''
    for dir in themes/*/; do
      key=$(basename "$dir")
      id=$(field id "${dir}manifest.json")
      printf '%s    "%s": {\n      "updates": [\n        {\n' "$sep" "$id"
      printf '          "version": "%s",\n' "$version"
      printf '          "update_link": "%s/download/v%s/%s-%s.xpi"\n' "$release_base" "$version" "$key" "$version"
      printf '        }\n      ]\n    }'
      sep=',
'
    done
    printf '\n  }\n}\n'
  } > dist/updates.json
  echo "built dist/updates.json"
fi
