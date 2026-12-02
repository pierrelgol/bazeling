#!/bin/sh
# Runs every exercise in exercises/ in order and stops at the first one that fails.
# Usage: bazel run //:bazeling [-- --n N | --start N | --reset]

cd "$BUILD_WORKSPACE_DIRECTORY" || exit 1

progress_file=.progress.txt
only=""
start=""
found=""
quiet_flags="--noshow_progress --test_output=errors --test_summary=none"
case "$1" in
    --reset) rm -f "$progress_file"; echo "Progress reset. Run 'bazel run //:bazeling' to start over."; exit 0 ;;
    --n) only="$2"; start="$2" ;;
    --start) start="$2" ;;
    "") ;;
    *) echo "usage: bazel run //:bazeling [-- --n N | --start N | --reset]"; exit 2 ;;
esac
if [ -z "$start" ]; then
    start=$(cat "$progress_file" 2>/dev/null || echo 1)
fi

check_exercise() {
    dir="$1"
    if [ -f "$dir/MODULE.bazel" ]; then
        # A nested module has its own Bazel server; stop it so they don't pile up.
        (cd "$dir" && bazel test $quiet_flags //...; status=$?; bazel shutdown 2>/dev/null; exit $status)
        return
    fi
    for kind in query cquery; do
        if [ -f "$dir/answer.$kind" ]; then
            actual=$(bazel "$kind" --noshow_progress --ui_event_filters=-info "$(cat "$dir/answer.$kind")") || return 1
            printf '%s\n' "$actual" | diff -u "$dir/expected.txt" - || { echo "Your $kind printed the lines marked '+', the expected ones are marked '-'."; return 1; }
            return
        fi
    done
    bazel test $quiet_flags "//$dir/..."
}

for dir in exercises/[0-9][0-9][0-9]_*; do
    number=$(basename "$dir" | cut -c1-3 | sed 's/^0*//')
    if [ "$number" -lt "$start" ]; then
        continue
    fi
    if [ -n "$only" ] && [ "$number" -ne "$only" ]; then
        continue
    fi

    found=yes
    echo "==> Checking $dir"
    if ! check_exercise "$dir" </dev/null; then
        echo ""
        echo "*** $dir is not solved yet. Edit the files in $dir and run 'bazel run //:bazeling' again."
        if [ -f "$dir/hint.txt" ]; then
            echo "Hint: $(cat "$dir/hint.txt")"
        fi
        exit 1
    fi
    if [ -z "$only" ]; then
        echo $((number + 1)) > "$progress_file"
    fi
done

if [ -n "$only" ]; then
    if [ -z "$found" ]; then
        echo "There is no exercise number $only."
        exit 2
    fi
    echo "Exercise $only is solved."
    exit 0
fi
echo ""
echo "All exercises are solved. You know Bazel now; go build something."
