#!/bin/sh
# Self-check for maintainers: every exercise in [FIRST, LAST] must fail as
# shipped and pass once the files from solutions/ are copied over it.
# Usage: tools/verify.sh [FIRST [LAST]]

set -u
cd "$(dirname "$0")/.." || exit 1
first="${1:-1}"
last="${2:-999}"
failures=0

numbers() {
    for dir in exercises/[0-9][0-9][0-9]_*; do
        number=$(basename "$dir" | cut -c1-3 | sed 's/^0*//')
        if [ "$number" -ge "$first" ] && [ "$number" -le "$last" ]; then
            echo "$number"
        fi
    done
}

healed=$(mktemp -d)
rsync -a --exclude 'bazel-*' --exclude '/.git' --exclude '/.progress.txt' ./ "$healed/"
rsync -a --checksum solutions/ "$healed/exercises/"

for number in $(numbers); do
    if bazel run //:bazeling -- --n "$number" >/dev/null 2>&1; then
        echo "FAIL $number: passes before being solved"
        failures=$((failures + 1))
    fi
    if ! (cd "$healed" && bazel run //:bazeling -- --n "$number" > "$healed/.log" 2>&1); then
        echo "FAIL $number: solution does not pass"
        sed 's/^/    /' "$healed/.log" | tail -30
        failures=$((failures + 1))
    fi
done

(cd "$healed" && bazel shutdown 2>/dev/null)
rm -rf "$healed"
echo "$failures failure(s)"
[ "$failures" -eq 0 ]
