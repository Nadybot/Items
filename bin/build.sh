#!/usr/bin/env bash
# Build the exports of all servers and the page of the site into dist/.
#
#   bin/build.sh
#
# Needs git, go and jq. The version of an export comes from the git history,
# VERSION overrides it.

set -euo pipefail
shopt -s nullglob
export LC_ALL=C # the same order of the patches everywhere
cd "$(dirname "$0")/.."

dimensions=(4 5 6)
out=dist

# <game version>-<day>.<n>: the UTC day of the last commit that changed what
# the export of a dimension is made of, and how many commits did so that day.
# Other commits keep the version, so no bot imports the same data again.
version() {
	local dimension=$1 game days day
	if [[ $(git rev-parse --is-shallow-repository) == true ]]; then
		echo "The version needs the whole git history, this is a shallow clone." >&2
		return 1
	fi
	game=$(jq -r '.version | split(".")[:3] | join(".")' base.json)
	days=$(TZ=UTC git log --first-parent --date=format-local:%Y%m%d --format=%cd -- \
		base.json ':(glob)patches/*.json' ":(glob)patches/rk$dimension/*.json" \
		':(glob)merger/*.go' ':(exclude,glob)merger/*_test.go')
	if [[ -z $days ]]; then
		echo "No data is committed yet, set VERSION to build anyway." >&2
		return 1
	fi
	day=${days%%$'\n'*}
	echo "$game-$day.$(grep -cx "$day" <<<"$days")"
}

# The AOIDs of all given lists as one sorted list, each only once
not_in_game() {
	local file
	for file; do
		jq -es 'length == 1 and (.[0] | type == "array" and
			all(.[]; type == "number" and . == floor and . > 0))' "$file" >/dev/null || {
			echo "$file is not a list of AOIDs." >&2
			return 1
		}
	done
	jq -cs 'add // [] | unique' "$@"
}

# A file in the directory of an unknown server would be ignored silently
for dir in patches/*/ not-in-game/*/; do
	[[ " ${dimensions[*]/#/rk} " == *" $(basename "$dir") "* ]] || {
		echo "$dir belongs to no server (${dimensions[*]/#/rk})." >&2
		exit 1
	}
done

tools=$(mktemp -d)
trap 'rm -rf "$tools"' EXIT
go build -C merger -o "$tools/merger" .
go build -C page -o "$tools/page" .

rm -rf "$out"
mkdir "$out"
for dimension in "${dimensions[@]}"; do
	version=${VERSION:-$(version "$dimension")}
	patches=()
	for file in patches/*.json "patches/rk$dimension"/*.json; do
		patches+=(--patch "$file")
	done
	"$tools/merger" --base base.json "${patches[@]}" --version "$version" \
		--out "$out/rk$dimension-items.json"
	not_in_game not-in-game/all.json not-in-game/rk"$dimension"/*.json \
		>"$out/rk$dimension-not-in-game.json"
done
"$tools/page" README.md >"$out/index.html"

cd "$out"
sha256sum -- *.json *.version >SHA256SUMS
