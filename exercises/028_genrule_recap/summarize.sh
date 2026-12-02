#!/bin/sh
for f in "$@"; do
  echo "$(basename "$f"): $(wc -l < "$f" | tr -d ' ')"
done
