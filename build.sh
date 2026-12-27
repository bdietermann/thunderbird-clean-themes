#!/bin/sh
# Builds the theme files (.xpi) and the all-in-one zip into dist/.
#
# What the themes are lives in src/, not here:
#   src/manifest.json  everything the themes' manifests share, version and
#                      update_url included
#   src/themes.json    "palettes": named sets of theme.colors;
#                      "variants": named sets of --cl-* token values;
#                      "themes": one entry per theme, in build order:
#                        key           file name (<key>-<version>.xpi)
#                        id            add-on id; never change it for a
#                                      released theme
#                        name, description
#                        color_scheme  light, dark or system
#                        palette       optional: a name from "palettes"
#                        colors        optional: colours on top of the palette
#                        variants      optional: names from "variants",
#                                      later ones win
# Each theme's manifest is src/manifest.json with the theme's entry merged
# in. Its stylesheet is src/theme.css, with @NAME@ and @VERSION@ replaced,
# and a :root block after it with the tokens of its variants. Each token
# must be defined in src/theme.css, where its comment says what it does.
#
# Needs: sh, jq, sed, zip. Run from anywhere:
#   ./build.sh                 themes update themselves from the GitHub
#                              releases named by update_url
#   ./build.sh update=false    no update_url: Thunderbird never replaces them
#
# Environment (optional; the release workflow sets both):
#   PATCH         third part of the version. src/manifest.json holds
#                 <major>.<minor> (2.0); a build makes it
#                 <major>.<minor>.<PATCH> (2.0.3). The release workflow
#                 counts releases per minor version from 1 (2.0.1, 2.0.2,
#                 ...), so every release is newer than the last and
#                 Thunderbird updates. Without it the patch is 0, older than
#                 any release, so the next update check replaces a local
#                 build with the latest release.
#   RELEASE_BASE  base URL of the GitHub releases. Default: update_url in
#                 src/manifest.json without /latest/download/updates.json.
#                 The built manifests get
#                 update_url = $RELEASE_BASE/latest/download/updates.json
#                 and dist/updates.json points each theme at
#                 $RELEASE_BASE/download/v<version>/<key>-<version>.xpi.
set -eu
cd "$(dirname "$0")"

template=src/manifest.json
data=src/themes.json
command -v jq >/dev/null || { echo "build.sh needs jq (for example: sudo apt install jq)." >&2; exit 1; }
jq empty "$template" "$data" || { echo "$template or $data is not valid JSON." >&2; exit 1; }

base_version=$(jq -r '.version // empty' "$template")
case "$base_version" in
  ''|*[!0-9.]*|.*|*.|*..*|*.*.*|"${base_version%.*}") echo "$template: version must be <major>.<minor> (e.g. \"2.0\"), not \"$base_version\"." >&2; exit 1 ;;
esac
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
suffix=/latest/download/updates.json
if [ -n "${RELEASE_BASE:-}" ]; then
  release_base=${RELEASE_BASE%/}
else
  update_url=$(jq -r '.browser_specific_settings.gecko.update_url // empty' "$template")
  case "$update_url" in
    *"$suffix") release_base=${update_url%"$suffix"} ;;
    *) echo "$template: update_url must end in $suffix." >&2; exit 1 ;;
  esac
fi
[ "$update" = true ] || release_base=

# Every mistake in src/themes.json at once, one per line.
problems=$(jq -r '
  (.palettes // {}) as $palettes
  | (.variants // {}) as $variants
  | if (.themes | type) != "array" or (.themes | length) == 0 then "\"themes\" must list at least one theme"
    else
      (.themes[] | (.key // "?") as $k
        | (if (.key | type) != "string" or (.key | test("^[a-z0-9-]+$") | not) then "\($k): key must be lowercase letters, digits and dashes" else empty end),
          (["id", "name", "description"][] as $f | if (.[$f] | type) != "string" or .[$f] == "" then "\($k): \($f) is missing" else empty end),
          (if .color_scheme | IN("light", "dark", "system") | not then "\($k): color_scheme must be light, dark or system" else empty end),
          (if has("palette") and (.palette as $p | $palettes | has($p | tostring) | not) then "\($k): no palette \"\(.palette)\"" else empty end),
          (if has("colors") and (.colors | type) != "object" then "\($k): colors must be an object" else empty end),
          (if has("variants") and (.variants | type) != "array" then "\($k): variants must be a list"
           else (.variants // [])[] | select(. as $v | $variants | has($v | tostring) | not) | "\($k): no variant \"\(.)\"" end)),
      ($variants | to_entries[] | .key as $v | .value
        | if type != "object" then "variant \($v): must be an object of tokens"
          else to_entries[]
            | (if .key | test("^--cl-[a-z0-9-]+$") | not then "variant \($v): \(.key) is not a --cl-* token" else empty end),
              (if (.value | type) != "string" or (.value | test("^[^;{}]+$") | not) then "variant \($v): \(.key) needs a plain CSS value" else empty end)
          end),
      ([.themes[].key] | group_by(.)[] | select(length > 1) | "\(.[0]): key used twice"),
      ([.themes[].id] | group_by(.)[] | select(length > 1) | "\(.[0]): id used twice")
    end' "$data")
[ -z "$problems" ] || { printf '%s:\n%s\n' "$data" "$problems" >&2; exit 1; }

# A token theme.css never defines would do nothing: almost always a typo.
for token in $(jq -r '.variants // {} | .[] | keys[]' "$data" | sort -u); do
  grep -q -- "^[[:space:]]*$token:" src/theme.css || {
    echo "$data: $token is not defined in src/theme.css." >&2
    exit 1
  }
done

rm -rf dist
mkdir -p dist/work

keys=$(jq -r '.themes[].key' "$data")
for key in $keys; do
  work="dist/work/$key"
  mkdir -p "$work"

  # The shared manifest with the theme's entry merged in. name and
  # description go right after manifest_version, the order of a hand-written
  # manifest; Thunderbird does not care.
  jq --slurpfile data "$data" --arg key "$key" --arg version "$version" \
     --arg update_url "${release_base:+$release_base$suffix}" '
    $data[0] as $d
    | ($d.themes[] | select(.key == $key)) as $t
    | {manifest_version, name: $t.name, description: $t.description} + .
    | .version = $version
    | .browser_specific_settings.gecko = ({id: $t.id} + .browser_specific_settings.gecko)
    | if $update_url == "" then del(.browser_specific_settings.gecko.update_url)
      else .browser_specific_settings.gecko.update_url = $update_url end
    | {theme_experiment} as $experiment
    | del(.theme_experiment)
    # The palette, then the colours of the theme itself over it. A theme with
    # neither (Auto) gets no colours and follows the system.
    | .theme = ((if $t.palette or $t.colors then {colors: (($d.palettes[$t.palette // ""] // {}) + ($t.colors // {}))} else {} end)
                + {properties: {color_scheme: $t.color_scheme, content_color_scheme: $t.color_scheme}})
    | . + $experiment
    ' "$template" > "$work/manifest.json"

  name=$(jq -r '.name' "$work/manifest.json")
  name_sed=$(printf '%s' "$name" | sed 's/[\/&]/\\&/g')
  sed "s/@NAME@/$name_sed/g; s/@VERSION@/$version/g" src/theme.css > "$work/theme.css"
  # The variant tokens, after theme.css so they win. Inside the same
  # high-contrast guard as the rest.
  jq -r --arg key "$key" '
    . as $d
    | ($d.themes[] | select(.key == $key) | .variants // []) as $names
    | (reduce $names[] as $n ({}; . + $d.variants[$n])) as $tokens
    | if ($tokens | length) == 0 then empty else
        "",
        "/* Variant tokens: \($names | join(", ")), from src/themes.json. What each",
        "   does: section 1 above. */",
        "@media not (prefers-contrast) {",
        "  :root {",
        ($tokens | to_entries[] | "    \(.key): \(.value);"),
        "  }",
        "}"
      end' "$data" >> "$work/theme.css"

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
  jq --arg version "$version" --arg base "$release_base" '
    {addons: (.themes | map({key: .id, value: {updates: [{
      version: $version,
      update_link: "\($base)/download/v\($version)/\(.key)-\($version).xpi"
    }]}}) | from_entries)}' "$data" > dist/updates.json
  echo "built dist/updates.json"
fi
